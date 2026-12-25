// lib/features/fixed_bills/presentation/widgets/bill_status_tile.dart

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/financial_period.dart';
import '../../domain/fixed_bill.dart';
import '../../domain/fixed_bill_summary.dart';
import 'pay_bill_sheet.dart';

/// Linha de uma conta fixa no período: vencimento, previsto, pago e o
/// botão de lançamento rápido.
class BillStatusTile extends StatelessWidget {
  const BillStatusTile({
    super.key,
    required this.status,
    required this.month,
    required this.startDay,
    this.onTap,
  });

  final BillStatus status;
  final DateTime month;
  final int startDay;
  final VoidCallback? onTap;

  /// Data sugerida: hoje se estiver no período; senão o vencimento ou o
  /// último dia do período.
  /// Quando o banco paga sozinho, a data é a do vencimento.
  DateTime _suggestedDate() {
    final due = status.dueDate;
    if (status.bill.payment.isAutomatic && due != null) return due;
    final (start, end) = FinancialPeriod.range(month, startDay);
    final now = DateTime.now();
    if (!now.isBefore(start) && !now.isAfter(end)) return now;
    return status.dueDate ?? DateTime(end.year, end.month, end.day);
  }

  @override
  Widget build(BuildContext context) {
    final bill = status.bill;
    final scheme = Theme.of(context).colorScheme;
    final overdue = status.isOverdue(DateTime.now());
    final color = bill.isIncome ? context.palette.income : context.palette.expense;

    final subtitle = <String>[
      if (status.dueDate != null)
        'Vence ${DateFormatter.dayMonth(status.dueDate!)}',
      'Previsto ${CurrencyFormatter.format(bill.expectedAmount)}',
      if (bill.payment.isAutomatic) bill.payment.label.toLowerCase(),
      if (overdue) 'atrasada',
      if (status.awaitsConfirmation(DateTime.now())) 'confirme se foi pago',
    ].join(' · ');

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(
          status.isPaid
              ? Icons.check_rounded
              : (bill.isIncome
                  ? Icons.arrow_downward_rounded
                  : switch (bill.payment) {
                      BillPayment.manual => Icons.receipt_long_outlined,
                      BillPayment.autoDebit => Icons.autorenew_rounded,
                      BillPayment.scheduled => Icons.event_available_outlined,
                    }),
          color: status.isPaid ? context.palette.income : color,
        ),
      ),
      title: Text(bill.name),
      subtitle: Text(
        subtitle,
        style: overdue ? TextStyle(color: scheme.error) : null,
      ),
      trailing: status.isPaid
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(status.paid),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (status.difference != 0)
                  Text(
                    CurrencyFormatter.formatSigned(status.difference),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            )
          : FilledButton.tonal(
              onPressed: () => showPayBillSheet(
                context,
                bill: bill,
                suggestedDate: _suggestedDate(),
              ),
              // O tema deixa botões com largura total; no trailing do
              // ListTile isso espremia o título até uma letra por linha.
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              child: Text(bill.payAction),
            ),
    );
  }
}
