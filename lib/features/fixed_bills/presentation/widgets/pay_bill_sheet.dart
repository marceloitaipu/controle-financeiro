// lib/features/fixed_bills/presentation/widgets/pay_bill_sheet.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../../shared/widgets/amount_field.dart';
import '../../../accounts/presentation/providers/account_providers.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/fixed_bill.dart';
import '../providers/fixed_bill_providers.dart';

/// Abre o lançamento rápido de uma conta fixa.
///
/// O valor vem preenchido com o previsto e a data com [suggestedDate].
/// Retorna true quando o lançamento foi salvo.
Future<bool?> showPayBillSheet(
  BuildContext context, {
  required FixedBill bill,
  required DateTime suggestedDate,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PayBillSheet(bill: bill, suggestedDate: suggestedDate),
  );
}

class _PayBillSheet extends ConsumerStatefulWidget {
  const _PayBillSheet({required this.bill, required this.suggestedDate});

  final FixedBill bill;
  final DateTime suggestedDate;

  @override
  ConsumerState<_PayBillSheet> createState() => _PayBillSheetState();
}

class _PayBillSheetState extends ConsumerState<_PayBillSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late DateTime _date;
  String? _accountId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: CurrencyInputFormatter()
          .formatValue(widget.bill.expectedAmount / 100),
    );
    _date = widget.suggestedDate;
    _accountId = widget.bill.accountId;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.bill.payment.isAutomatic) {
      // O app pode ter lançado o vencimento com esta tela aberta.
      final bills = ref.read(watchFixedBillsProvider).value ?? const [];
      final now = bills.where((b) => b.id == widget.bill.id).firstOrNull;
      final from = now?.autoFrom;
      if (from != null &&
          from != widget.bill.autoFrom &&
          widget.suggestedDate.isBefore(from)) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop(false);
        messenger.showSnackBar(
          const SnackBar(content: Text('Este pagamento já está lançado.')),
        );
        return;
      }
    }
    final cents =
        (CurrencyInputFormatter.extractValue(_amount.text) * 100).round();
    setState(() => _saving = true);
    final now = DateTime.now();
    final tx = Transaction(
      id: '',
      userId: ref.read(currentUserIdProvider),
      type: widget.bill.type,
      amount: cents,
      date: _date,
      description: widget.bill.name,
      accountId: _accountId!,
      categoryId: widget.bill.categoryId,
      subcategoryId: widget.bill.subcategoryId,
      fixedBillId: widget.bill.id,
      createdAt: now,
      updatedAt: now,
    );
    final ok =
        await ref.read(transactionProvider.notifier).createTransaction(tx);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o lançamento.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(watchAccountsProvider).value ?? const [];
    if (_accountId != null && accounts.every((a) => a.id != _accountId)) {
      _accountId = null;
    }
    _accountId ??= accounts.isNotEmpty ? accounts.first.id : null;
    final verb = widget.bill.payAction;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$verb ${widget.bill.name}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            AmountField(controller: _amount, autofocus: true),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('Data'),
              trailing: Text(DateFormatter.shortDate(_date)),
              onTap: _pickDate,
            ),
            DropdownButtonFormField<String>(
              initialValue: _accountId,
              decoration: const InputDecoration(labelText: 'Conta bancária'),
              items: [
                for (final a in accounts)
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
              ],
              onChanged: (v) => setState(() => _accountId = v),
              validator: (v) => v == null ? 'Escolha a conta' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(verb),
            ),
          ],
        ),
      ),
    );
  }
}
