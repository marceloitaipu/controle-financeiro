// lib/features/credit_cards/domain/invoice_calculator.dart

import '../../transactions/domain/entities/transaction.dart';
import 'entities/credit_card.dart';
import 'entities/invoice.dart';

/// Mês da fatura ('YYYY-MM') de uma compra feita em [date].
///
/// Compras antes do dia de fechamento entram na fatura do próprio mês; do
/// fechamento em diante, na do mês seguinte.
String computeInvoiceYearMonth(DateTime date, int closingDay) {
  final month = date.day < closingDay ? date.month : date.month + 1;
  final d = DateTime(date.year, month);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}';
}

/// [date] mais [months] meses, sem passar para o mês seguinte quando o dia
/// não existe (31/01 mais um mês é 28/02, não 03/03).
DateTime addMonths(DateTime date, int months) {
  final lastDay = DateTime(date.year, date.month + months + 1, 0).day;
  return DateTime(
    date.year,
    date.month + months,
    date.day > lastDay ? lastDay : date.day,
  );
}

/// Se [t] é uma compra no cartão que conta na fatura.
bool isCardPurchase(Transaction t, String cardId) =>
    t.creditCardId == cardId && t.status != TransactionStatus.cancelled;

/// Mês da fatura de uma compra, respeitando as faturas já pagas.
///
/// Mudar o dia de fechamento do cartão não pode tirar uma compra da fatura
/// em que ela foi paga, nem pôr uma compra em aberto numa fatura já paga.
String invoiceMonthOf(DateTime date, int closingDay, List<Invoice> saved) {
  final paid = saved.where((i) => i.status == InvoiceStatus.paid).toList()
    ..sort((a, b) => a.closingDate.compareTo(b.closingDate));
  for (final i in paid) {
    if (date.isBefore(i.closingDate) &&
        !date.isBefore(addMonths(i.closingDate, -1))) {
      return i.yearMonth;
    }
  }
  final paidMonths = {for (final i in paid) i.yearMonth};
  var yearMonth = computeInvoiceYearMonth(date, closingDay);
  while (paidMonths.contains(yearMonth)) {
    final [year, month] = yearMonth.split('-').map(int.parse).toList();
    yearMonth = computeInvoiceYearMonth(DateTime(year, month + 1), 2);
  }
  return yearMonth;
}

/// Faturas de [card], da mais recente para a mais antiga.
///
/// O total de cada fatura é sempre a soma das compras do ciclo, então editar
/// ou apagar uma compra corrige a fatura na hora. [saved] traz os documentos
/// gravados, usados para saber quais já foram pagas.
List<Invoice> buildInvoices({
  required CreditCard card,
  required List<Transaction> transactions,
  required List<Invoice> saved,
  required DateTime now,
}) {
  final totals = <String, int>{};
  for (final t in transactions.where((t) => isCardPurchase(t, card.id))) {
    final ym = invoiceMonthOf(t.date, card.closingDay, saved);
    totals[ym] = (totals[ym] ?? 0) + t.amount;
  }
  final savedByMonth = {for (final i in saved) i.yearMonth: i};

  final months = {...totals.keys, ...savedByMonth.keys}.toList()
    ..sort((a, b) => b.compareTo(a));
  return [
    for (final ym in months)
      _invoice(card, ym, totals[ym], savedByMonth[ym], now),
  ];
}

Invoice _invoice(
  CreditCard card,
  String yearMonth,
  int? total,
  Invoice? saved,
  DateTime now,
) {
  final parts = yearMonth.split('-');
  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);
  final closing = DateTime(year, month, card.closingDay);
  // Quem fecha dia 25 e vence dia 5 vence no mês seguinte.
  final due = DateTime(
    year,
    card.dueDay > card.closingDay ? month : month + 1,
    card.dueDay,
  );
  final paid = saved?.status == InvoiceStatus.paid;
  return Invoice(
    id: yearMonth,
    userId: card.userId,
    creditCardId: card.id,
    yearMonth: yearMonth,
    // Fatura paga guarda as datas de quando foi paga.
    closingDate: paid ? saved!.closingDate : closing,
    dueDate: paid ? saved!.dueDate : due,
    totalAmount: total ?? (paid ? saved!.totalAmount : 0),
    status: paid
        ? InvoiceStatus.paid
        : now.isBefore(closing)
            ? InvoiceStatus.open
            : InvoiceStatus.closed,
    paidAt: paid ? saved!.paidAt : null,
    paymentTransactionId: paid ? saved!.paymentTransactionId : null,
    createdAt: saved?.createdAt ?? closing,
    updatedAt: saved?.updatedAt,
  );
}

/// Quanto do limite está ocupado: a soma das faturas ainda não pagas,
/// inclusive as parcelas dos próximos meses.
int usedLimit(Iterable<Invoice> invoices) => invoices
    .where((i) => i.status != InvoiceStatus.paid)
    .fold(0, (total, i) => total + i.totalAmount);

/// Faturas que a pessoa tem a pagar agora, da mais antiga para a mais nova:
/// todas as fechadas e a que está recebendo compras. Parcelas de faturas
/// futuras ficam de fora.
List<Invoice> payableInvoices(Iterable<Invoice> invoices) {
  final unpaid = invoices
      .where((i) => i.status != InvoiceStatus.paid && i.totalAmount > 0)
      .toList()
    ..sort((a, b) => a.yearMonth.compareTo(b.yearMonth));
  return [
    ...unpaid.where((i) => i.status == InvoiceStatus.closed),
    ...unpaid.where((i) => i.status == InvoiceStatus.open).take(1),
  ];
}
