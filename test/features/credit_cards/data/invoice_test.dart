import 'package:controle_financeiro/core/errors/app_exception.dart';
import 'package:controle_financeiro/features/credit_cards/data/datasources/credit_card_remote_datasource.dart';
import 'package:controle_financeiro/features/credit_cards/data/models/invoice_model.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';
import 'package:controle_financeiro/features/credit_cards/domain/invoice_calculator.dart';
import 'package:controle_financeiro/features/transactions/data/datasources/transaction_remote_datasource.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final card = CreditCard(
    id: 'c-1',
    userId: 'u1',
    name: 'Cartão',
    brand: CardBrand.visa,
    lastFourDigits: '1234',
    creditLimit: 100000,
    closingDay: 25,
    dueDay: 5,
    colorHex: '#000000',
    createdAt: DateTime(2026),
  );

  Transaction purchase(DateTime date, int amount,
          {TransactionStatus status = TransactionStatus.completed}) =>
      Transaction(
        id: '$date',
        userId: 'u1',
        type: TransactionType.expense,
        amount: amount,
        date: date,
        description: '',
        accountId: '',
        creditCardId: 'c-1',
        status: status,
        createdAt: date,
      );

  List<Invoice> build(List<Transaction> txs, {List<Invoice> saved = const []}) =>
      buildInvoices(
        card: card,
        transactions: txs,
        saved: saved,
        now: DateTime(2026, 12, 26),
      );

  test('fatura soma só as compras do ciclo e vence depois de fechar', () {
    final list = build([
      purchase(DateTime(2026, 12, 24), 1000),
      purchase(DateTime(2026, 12, 25), 300),
      purchase(DateTime(2026, 12, 1), 50, status: TransactionStatus.cancelled),
    ]);
    expect(list.map((i) => (i.yearMonth, i.totalAmount, i.status)), [
      ('2027-01', 300, InvoiceStatus.open),
      ('2026-12', 1000, InvoiceStatus.closed),
    ]);
    expect(list.last.closingDate, DateTime(2026, 12, 25));
    expect(list.last.dueDate, DateTime(2027, 1, 5));
  });

  test('mudar o fechamento não mexe no que já foi pago', () {
    final before = build([purchase(DateTime(2026, 12, 20), 1000)]).single;
    final paid = before.copyWith(status: InvoiceStatus.paid);

    // Fechamento de 25 para 15: a compra de 20/12 iria para janeiro.
    final list = buildInvoices(
      card: card.copyWith(closingDay: 15),
      transactions: [
        purchase(DateTime(2026, 12, 20), 1000),
        purchase(DateTime(2026, 12, 26), 70),
      ],
      saved: [paid],
      now: DateTime(2026, 12, 26),
    );
    expect(list.map((i) => (i.yearMonth, i.totalAmount, i.status)), [
      ('2027-01', 70, InvoiceStatus.open),
      ('2026-12', 1000, InvoiceStatus.paid),
    ]);
  });

  test('compra nova não entra em fatura já paga', () {
    final paid = buildInvoices(
      card: card.copyWith(closingDay: 15),
      transactions: [purchase(DateTime(2026, 12, 10), 1000)],
      saved: const [],
      now: DateTime(2026, 12, 26),
    ).single.copyWith(status: InvoiceStatus.paid);
    // Fechamento de 15 para 25: 20/12 cairia em dezembro, que está paga.
    final list = build([purchase(DateTime(2026, 12, 20), 50)], saved: [paid]);
    expect(list.first.yearMonth, '2027-01');
    expect(list.first.totalAmount, 50);
  });

  test('parcela de 31/01 cai em 28/02', () {
    expect(addMonths(DateTime(2027, 1, 31), 1), DateTime(2027, 2, 28));
    expect(addMonths(DateTime(2026, 12, 31), 2), DateTime(2027, 2, 28));
    expect(addMonths(DateTime(2026, 12, 10), 1), DateTime(2027, 1, 10));
  });

  test('pagar tira da conta uma vez; apagar o pagamento reabre', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.doc('users/u1/accounts/a1').set({'balance': 5000});
    final ds = CreditCardRemoteDataSourceImpl(firestore: firestore);
    final invoice = InvoiceModel.fromEntity(
        build([purchase(DateTime(2026, 12, 10), 1000)]).single);

    Future<void> pay() => ds.payInvoice(
          userId: 'u1',
          invoice: invoice,
          paymentAccountId: 'a1',
          description: 'Pagamento',
        );
    Future<Object?> balance() async =>
        (await firestore.doc('users/u1/accounts/a1').get()).data()!['balance'];

    await pay();
    await expectLater(pay(), throwsA(isA<ConflictException>()));
    expect(await balance(), 4000);

    final saved = await ds.watchInvoices('u1', 'c-1').first;
    expect(saved.single.status, InvoiceStatus.paid);

    final txs = TransactionRemoteDataSourceImpl(firestore: firestore);
    final payment = (await txs.watchTransactions('u1').first).single;
    // As compras já contam como despesa; o pagamento não pode contar de novo.
    expect(payment.type, TransactionType.transfer);

    await txs.deleteTransaction(payment);
    expect(await balance(), 5000);
    expect(await ds.watchInvoices('u1', 'c-1').first, isEmpty);
  });
}
