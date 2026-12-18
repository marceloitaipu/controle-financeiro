// lib/features/fixed_bills/presentation/pages/fixed_bill_form_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../../../shared/widgets/amount_field.dart';
import '../../../accounts/presentation/providers/account_providers.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../domain/fixed_bill.dart';
import '../providers/fixed_bill_providers.dart';

/// Cadastro e edição de conta fixa.
class FixedBillFormPage extends ConsumerStatefulWidget {
  const FixedBillFormPage({super.key, this.bill});

  /// Quando não nulo, edita esta conta.
  final FixedBill? bill;

  @override
  ConsumerState<FixedBillFormPage> createState() => _FixedBillFormPageState();
}

class _FixedBillFormPageState extends ConsumerState<FixedBillFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  TransactionType _type = TransactionType.expense;
  int? _dueDay;
  String? _categoryId;
  String? _accountId;
  bool _active = true;
  bool _saving = false;

  bool get _isEdit => widget.bill != null;

  @override
  void initState() {
    super.initState();
    final b = widget.bill;
    if (b != null) {
      _name.text = b.name;
      _amount.text =
          CurrencyInputFormatter().formatValue(b.expectedAmount / 100);
      _type = b.type;
      _dueDay = b.dueDay;
      _categoryId = b.categoryId;
      _accountId = b.accountId;
      _active = b.active;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final bill = FixedBill(
      id: widget.bill?.id ?? '',
      name: _name.text.trim(),
      type: _type,
      expectedAmount:
          (CurrencyInputFormatter.extractValue(_amount.text) * 100).round(),
      dueDay: _dueDay,
      categoryId: _categoryId,
      accountId: _accountId,
      active: _active,
    );
    try {
      await ref.read(fixedBillDataSourceProvider).save(bill);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar a conta.')),
      );
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir conta fixa?'),
        content: const Text(
          'Os lançamentos já feitos continuam no histórico.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await ref.read(fixedBillDataSourceProvider).delete(widget.bill!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categoryType = _type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;
    final categories =
        ref.watch(watchCategoriesProvider(categoryType)).value ?? const [];
    final accounts = ref.watch(watchAccountsProvider).value ?? const [];
    final categoryValue =
        categories.any((c) => c.id == _categoryId) ? _categoryId : null;
    final accountValue =
        accounts.any((a) => a.id == _accountId) ? _accountId : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Editar conta fixa' : 'Nova conta fixa'),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Excluir',
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Despesa'),
                  icon: Icon(Icons.arrow_upward_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Receita'),
                  icon: Icon(Icons.arrow_downward_rounded),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _categoryId = null;
              }),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Ex.: Aluguel, Internet, Salário',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AmountField(controller: _amount, label: 'Valor previsto por mês'),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int?>(
              initialValue: _dueDay,
              decoration: const InputDecoration(labelText: 'Dia do vencimento'),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Sem dia certo'),
                ),
                for (var d = 1; d <= 31; d++)
                  DropdownMenuItem<int?>(value: d, child: Text('Dia $d')),
              ],
              onChanged: (v) => setState(() => _dueDay = v),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String?>(
              key: ValueKey('cat-${_type.name}'),
              initialValue: categoryValue,
              decoration: const InputDecoration(labelText: 'Categoria'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Nenhuma'),
                ),
                for (final c in categories)
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String?>(
              initialValue: accountValue,
              decoration: const InputDecoration(
                labelText: 'Conta bancária sugerida',
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Escolher na hora'),
                ),
                for (final a in accounts)
                  DropdownMenuItem<String?>(value: a.id, child: Text(a.name)),
              ],
              onChanged: (v) => setState(() => _accountId = v),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ativa'),
              subtitle: const Text('Desligue para parar de prever esta conta'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEdit ? 'Salvar' : 'Criar conta fixa'),
            ),
          ],
        ),
      ),
    );
  }
}
