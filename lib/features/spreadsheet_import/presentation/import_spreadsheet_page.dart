// lib/features/spreadsheet_import/presentation/import_spreadsheet_page.dart

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/providers/firebase_providers.dart';
import '../../accounts/presentation/providers/account_providers.dart';
import '../../categories/presentation/providers/category_providers.dart';
import '../../fixed_bills/presentation/providers/fixed_bill_providers.dart';
import '../data/spreadsheet_importer.dart';
import '../domain/spreadsheet_parser.dart';

/// Importa a planilha "Gastos pessoais" (.xlsx): contas fixas e
/// lançamentos.
class ImportSpreadsheetPage extends ConsumerStatefulWidget {
  const ImportSpreadsheetPage({super.key});

  @override
  ConsumerState<ImportSpreadsheetPage> createState() =>
      _ImportSpreadsheetPageState();
}

class _ImportSpreadsheetPageState extends ConsumerState<ImportSpreadsheetPage> {
  SpreadsheetData? _data;
  String? _fileName;
  String? _error;
  String? _accountId;
  bool _busy = false;
  ImportResult? _result;

  Future<void> _pick() async {
    setState(() {
      _error = null;
      _result = null;
    });
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
    );
    if (files.isEmpty) return;
    final file = files.first;
    try {
      final data = SpreadsheetParser.parseBytes(await file.readAsBytes());
      setState(() {
        _data = data;
        _fileName = file.name;
      });
    } on FormatException catch (e) {
      setState(() {
        _data = null;
        _error = e.message;
      });
    } catch (_) {
      setState(() {
        _data = null;
        _error = 'Arquivo não reconhecido. Use um .xlsx salvo pelo Excel '
            'ou pelo Google Planilhas.';
      });
    }
  }

  Future<void> _import() async {
    final data = _data;
    final accountId = _accountId;
    if (data == null || accountId == null) return;
    setState(() => _busy = true);
    try {
      final categories = await ref.read(watchCategoriesProvider(null).future);
      final bills = await ref.read(watchFixedBillsProvider.future);
      final result = await SpreadsheetImporter(
        ref.read(firebaseFirestoreProvider),
        ref.read(currentUserIdProvider),
      ).run(
        data: data,
        accountId: accountId,
        categories: categories,
        existingBills: bills,
      );
      if (mounted) setState(() => _result = result);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Falha ao gravar. Tente de novo.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(watchAccountsProvider).value ?? const [];
    if (_accountId != null && accounts.every((a) => a.id != _accountId)) {
      _accountId = null;
    }
    _accountId ??= accounts.isNotEmpty ? accounts.first.id : null;
    final data = _data;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Importar planilha')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const Text(
            'Escolha a planilha de gastos (.xlsx). A aba Contas vira contas '
            'fixas e a aba Lançamentos vira transações. Importar de novo '
            'não duplica nada, e o saldo das contas bancárias não muda.',
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(_fileName ?? 'Escolher arquivo'),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (data != null) ...[
            const SizedBox(height: AppSpacing.xl),
            Text('O que foi encontrado', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text('${data.bills.length} contas fixas'),
            Text('${data.entries.length} lançamentos'
                '${_entriesRange(data)}'),
            if (data.skippedRows > 0)
              Text(
                '${data.skippedRows} linhas ignoradas (sem data, valor ou '
                'conta conhecida)',
              ),
            const SizedBox(height: AppSpacing.md),
            for (final b in data.bills.take(8))
              Text(
                '• ${b.name}'
                '${b.expectedAmount > 0 ? ' (${CurrencyFormatter.format(b.expectedAmount)})' : ''}',
                style: text.bodySmall,
              ),
            if (data.bills.length > 8)
              Text('• e mais ${data.bills.length - 8}', style: text.bodySmall),
            const SizedBox(height: AppSpacing.lg),
            DropdownButtonFormField<String>(
              initialValue: _accountId,
              decoration: const InputDecoration(
                labelText: 'Conta bancária dos lançamentos',
              ),
              items: [
                for (final a in accounts)
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
              ],
              onChanged: (v) => setState(() => _accountId = v),
            ),
            if (accounts.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: Text('Cadastre uma conta bancária antes de importar.'),
              ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: (_busy || _accountId == null || _result != null)
                  ? null
                  : _import,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Importar'),
            ),
          ],
          if (_result != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Pronto. ${_result!.newBills} contas fixas novas, '
                  '${_result!.newCategories} categorias novas e '
                  '${_result!.entries} lançamentos importados.',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _entriesRange(SpreadsheetData data) {
    if (data.entries.isEmpty) return '';
    final dates = data.entries.map((e) => e.date).toList()..sort();
    return ' (${DateFormatter.shortDate(dates.first)} a '
        '${DateFormatter.shortDate(dates.last)})';
  }
}
