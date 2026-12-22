// lib/features/fixed_bills/domain/fixed_bill_summary.dart

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/financial_period.dart';
import '../../transactions/domain/entities/transaction.dart';
import 'fixed_bill.dart';

/// Situação de uma conta fixa em um período: previsto x pago.
final class BillStatus {
  const BillStatus({
    required this.bill,
    required this.paid,
    required this.dueDate,
  });

  final FixedBill bill;

  /// Total lançado para a conta no período, em centavos.
  final int paid;

  final DateTime? dueDate;

  bool get isPaid => paid > 0;

  /// Diferença pago − previsto (positivo: pagou a mais).
  int get difference => paid - bill.expectedAmount;

  /// Em aberto e com vencimento já passado em relação a [today].
  ///
  /// Contas que o banco paga sozinho não atrasam: ver [awaitsConfirmation].
  bool isOverdue(DateTime today) {
    final due = dueDate;
    if (isPaid || due == null || bill.payment.isAutomatic) return false;
    final t = DateTime(today.year, today.month, today.day);
    return due.isBefore(t);
  }

  /// O banco já deve ter pago (vencimento chegou), mas falta confirmar
  /// o lançamento no app.
  bool awaitsConfirmation(DateTime today) {
    final due = dueDate;
    if (isPaid || due == null || !bill.payment.isAutomatic) return false;
    return !due.isAfter(DateTime(today.year, today.month, today.day));
  }
}

/// Lançamentos que contam nos totais: concluídos e que não são
/// transferências.
bool _counts(Transaction t) =>
    t.status == TransactionStatus.completed &&
    t.type != TransactionType.transfer;

/// Situação das contas que valem no período de [month] (ativas e dentro
/// do intervalo de meses, se houver).
///
/// [transactions] pode trazer lançamentos de fora do período; eles são
/// ignorados. A lista volta ordenada pelo vencimento.
List<BillStatus> billStatusFor({
  required List<FixedBill> bills,
  required List<Transaction> transactions,
  required DateTime month,
  required int startDay,
}) {
  final (start, end) = FinancialPeriod.range(month, startDay);
  final paid = <String, int>{};
  for (final t in transactions) {
    final id = t.fixedBillId;
    if (id == null || !_counts(t)) continue;
    if (t.date.isBefore(start) || t.date.isAfter(end)) continue;
    paid[id] = (paid[id] ?? 0) + t.amount;
  }
  final list = [
    for (final b in bills.where((b) => b.appliesTo(month, startDay)))
      BillStatus(
        bill: b,
        paid: paid[b.id] ?? 0,
        dueDate: b.dueDateIn(month, startDay),
      ),
  ];
  list.sort((a, b) {
    final da = a.dueDate, db = b.dueDate;
    if (da == null && db == null) return a.bill.name.compareTo(b.bill.name);
    if (da == null) return 1;
    if (db == null) return -1;
    return da.compareTo(db);
  });
  return list;
}

/// Totais de um período no resumo anual.
final class PeriodSummary {
  const PeriodSummary({
    required this.month,
    required this.income,
    required this.expense,
    required this.paidByBill,
  });

  final DateTime month;

  /// Todas as receitas concluídas do período, em centavos.
  final int income;

  /// Todas as despesas concluídas do período, em centavos.
  final int expense;

  /// Total lançado por conta fixa (id → centavos).
  final Map<String, int> paidByBill;

  /// O que sobrou no período (receitas − despesas).
  int get balance => income - expense;
}

/// Resumo de um ano: 12 períodos e o previsto das contas fixas.
final class AnnualSummary {
  const AnnualSummary({
    required this.year,
    required this.startDay,
    required this.periods,
    required this.bills,
  });

  final int year;

  /// Dia em que começa o mês financeiro.
  final int startDay;
  final List<PeriodSummary> periods;

  /// Contas ativas, na ordem em que aparecem no resumo.
  final List<FixedBill> bills;

  int get totalIncome => periods.fold(0, (s, p) => s + p.income);
  int get totalExpense => periods.fold(0, (s, p) => s + p.expense);
  int get totalBalance => totalIncome - totalExpense;

  /// Receitas previstas: média por mês no ano, contando cada conta só nos
  /// meses em que ela vale.
  int get expectedIncomePerMonth => _averageExpected(income: true);

  /// Despesas previstas: média por mês no ano, contando cada conta só nos
  /// meses em que ela vale.
  int get expectedExpensePerMonth => _averageExpected(income: false);

  /// Previsto de receitas ou despesas no período de [month].
  int expectedIn(DateTime month, {required bool income}) => bills
      .where((b) => b.isIncome == income && b.appliesTo(month, startDay))
      .fold(0, (s, b) => s + b.expectedAmount);

  int _averageExpected({required bool income}) {
    var total = 0;
    for (var m = 1; m <= 12; m++) {
      total += expectedIn(DateTime(year, m), income: income);
    }
    return (total / 12).round();
  }

  /// Total lançado para [billId] no ano.
  int paidInYear(String billId) =>
      periods.fold(0, (s, p) => s + (p.paidByBill[billId] ?? 0));
}

/// Monta o resumo dos 12 períodos de [year] (janeiro a dezembro).
AnnualSummary buildAnnualSummary({
  required List<FixedBill> bills,
  required List<Transaction> transactions,
  required int year,
  required int startDay,
}) {
  final periods = <PeriodSummary>[];
  for (var m = 1; m <= 12; m++) {
    final month = DateTime(year, m);
    final (start, end) = FinancialPeriod.range(month, startDay);
    var income = 0;
    var expense = 0;
    final paid = <String, int>{};
    for (final t in transactions) {
      if (!_counts(t)) continue;
      if (t.date.isBefore(start) || t.date.isAfter(end)) continue;
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
      final id = t.fixedBillId;
      if (id != null) paid[id] = (paid[id] ?? 0) + t.amount;
    }
    periods.add(PeriodSummary(
      month: month,
      income: income,
      expense: expense,
      paidByBill: paid,
    ));
  }
  // Contas que valem em algum mês do ano.
  final active = bills
      .where((b) => [
            for (var m = 1; m <= 12; m++) DateTime(year, m),
          ].any((month) => b.appliesTo(month, startDay)))
      .toList()
    ..sort((a, b) {
      if (a.isIncome != b.isIncome) return a.isIncome ? -1 : 1;
      return a.name.compareTo(b.name);
    });
  return AnnualSummary(
    year: year,
    startDay: startDay,
    periods: periods,
    bills: active,
  );
}

/// Avisos de vencimento: um por conta de despesa em aberto com dia de
/// vencimento, na ordem das datas. Contas repetidas entre períodos
/// aparecem uma vez para cada vencimento.
List<({String title, String body, DateTime date})> billReminders(
  Iterable<BillStatus> statuses,
) {
  final list = [
    for (final s in statuses)
      if (!s.isPaid && !s.bill.isIncome && s.dueDate != null)
        (
          title: switch (s.bill.payment) {
            BillPayment.manual => 'Vence hoje: ${s.bill.name}',
            BillPayment.autoDebit => 'Débito automático hoje: ${s.bill.name}',
            BillPayment.scheduled =>
              'Pagamento programado hoje: ${s.bill.name}',
          },
          body: [
            if (s.bill.expectedAmount > 0)
              'Valor previsto: '
                  '${CurrencyFormatter.format(s.bill.expectedAmount)}',
            if (s.bill.payment.isAutomatic)
              'Confira o saldo e confirme no app.'
            else if (s.bill.expectedAmount <= 0)
              'Toque para abrir o app e registrar o pagamento.',
          ].join('. '),
          date: s.dueDate!,
        ),
  ];
  list.sort((a, b) => a.date.compareTo(b.date));
  return list;
}
