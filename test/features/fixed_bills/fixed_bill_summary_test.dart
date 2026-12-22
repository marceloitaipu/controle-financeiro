import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill.dart';
import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill_summary.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction _tx(
  DateTime date,
  int amount, {
  TransactionType type = TransactionType.expense,
  String? billId,
  TransactionStatus status = TransactionStatus.completed,
}) =>
    Transaction(
      id: '$date$amount',
      userId: 'u',
      type: type,
      amount: amount,
      date: date,
      description: '',
      accountId: 'a',
      status: status,
      fixedBillId: billId,
      createdAt: date,
    );

const _rent = FixedBill(
  id: 'rent',
  name: 'Aluguel',
  type: TransactionType.expense,
  expectedAmount: 150000,
  dueDay: 10,
);
const _phone = FixedBill(
  id: 'phone',
  name: 'Telefone',
  type: TransactionType.expense,
  expectedAmount: 8000,
  dueDay: 28,
);
const _salary = FixedBill(
  id: 'salary',
  name: 'Salário',
  type: TransactionType.income,
  expectedAmount: 800000,
  dueDay: 25,
);

void main() {
  group('FixedBill.appliesTo', () {
    final parcela = FixedBill(
      id: 'p',
      name: 'Parcela',
      type: TransactionType.expense,
      expectedAmount: 10000,
      startMonth: DateTime(2027, 2),
      endMonth: DateTime(2027, 4),
    );

    test('vale só entre o mês inicial e o final, inclusive', () {
      expect(parcela.appliesTo(DateTime(2027, 1), 25), isFalse);
      expect(parcela.appliesTo(DateTime(2027, 2), 25), isTrue);
      expect(parcela.appliesTo(DateTime(2027, 4), 25), isTrue);
      expect(parcela.appliesTo(DateTime(2027, 5), 25), isFalse);
    });

    test('sem intervalo vale sempre; inativa nunca vale', () {
      expect(_rent.appliesTo(DateTime(2030, 7), 25), isTrue);
      expect(_rent.copyWith(active: false).appliesTo(DateTime(2030, 7), 25),
          isFalse);
    });

    test('vencimento 25/12 começando em dezembro cai no período de janeiro',
        () {
      final copel = FixedBill(
        id: 'copel',
        name: 'Copel',
        type: TransactionType.expense,
        expectedAmount: 112500,
        dueDay: 25,
        startMonth: DateTime(2026, 12),
        endMonth: DateTime(2027, 12),
      );
      // Período de dezembro (25/11 a 24/12): venceria em 25/11, antes do início.
      expect(copel.appliesTo(DateTime(2026, 12), 25), isFalse);
      expect(copel.appliesTo(DateTime(2027, 1), 25), isTrue);
      // Último vencimento: 25/12/2027, no período de janeiro de 2028.
      expect(copel.appliesTo(DateTime(2028, 1), 25), isTrue);
      expect(copel.appliesTo(DateTime(2028, 2), 25), isFalse);
      // Mês de calendário: dezembro é dezembro.
      expect(copel.appliesTo(DateTime(2026, 12), 1), isTrue);
    });

    test('grava e lê ano/mês no Firestore', () {
      final map = parcela.toMap()..remove('updatedAt');
      expect(map['startMonth'], 202702);
      expect(map['endMonth'], 202704);
      final back = FixedBill.fromMap('p', map);
      expect(back.startMonth, DateTime(2027, 2));
      expect(back.endMonth, DateTime(2027, 4));
    });

    test('previsto anual conta cada conta só nos meses em que vale', () {
      final antiga = FixedBill(
        id: 'old',
        name: 'Antiga',
        type: TransactionType.expense,
        expectedAmount: 100000,
        endMonth: DateTime(2027, 6),
      );
      final nova = FixedBill(
        id: 'new',
        name: 'Nova',
        type: TransactionType.expense,
        expectedAmount: 200000,
        startMonth: DateTime(2027, 7),
      );
      final summary = buildAnnualSummary(
        bills: [antiga, nova],
        transactions: const [],
        year: 2027,
        startDay: 25,
      );
      expect(summary.expectedIn(DateTime(2027, 6), income: false), 100000);
      expect(summary.expectedIn(DateTime(2027, 7), income: false), 200000);
      // 6 × 1.000 + 6 × 2.000 = 18.000 no ano → média 1.500/mês.
      expect(summary.expectedExpensePerMonth, 150000);
    });

    test('billStatusFor ignora a conta fora do intervalo', () {
      List<String> ids(DateTime m) => billStatusFor(
            bills: [parcela, _rent],
            transactions: const [],
            month: m,
            startDay: 25,
          ).map((s) => s.bill.id).toList();
      expect(ids(DateTime(2027, 1)), ['rent']);
      expect(ids(DateTime(2027, 3)), containsAll(['p', 'rent']));
    });
  });

  group('FixedBill.dueDateIn', () {
    test('mês de calendário usa o próprio mês', () {
      expect(_rent.dueDateIn(DateTime(2027, 3), 1), DateTime(2027, 3, 10));
    });

    test('com início no dia 25, vencimento antes do 25 cai no mês final', () {
      expect(_rent.dueDateIn(DateTime(2027, 1), 25), DateTime(2027, 1, 10));
    });

    test('com início no dia 25, vencimento depois do 25 cai no mês anterior',
        () {
      expect(_phone.dueDateIn(DateTime(2027, 1), 25), DateTime(2026, 12, 28));
    });

    test('dia 31 em fevereiro vira o último dia', () {
      const bill = FixedBill(
        id: 'x',
        name: 'x',
        type: TransactionType.expense,
        expectedAmount: 1,
        dueDay: 31,
      );
      expect(bill.dueDateIn(DateTime(2027, 2), 1), DateTime(2027, 2, 28));
    });

    test('sem dia de vencimento devolve null', () {
      const bill = FixedBill(
        id: 'x',
        name: 'x',
        type: TransactionType.expense,
        expectedAmount: 1,
      );
      expect(bill.dueDateIn(DateTime(2027, 2), 1), isNull);
    });
  });

  group('billStatusFor', () {
    test('soma o pago por conta só dentro do período e ordena pelo vencimento',
        () {
      final list = billStatusFor(
        bills: const [_rent, _phone, _salary],
        transactions: [
          _tx(DateTime(2027, 1, 9), 150000, billId: 'rent'),
          _tx(DateTime(2027, 1, 30), 150000, billId: 'rent'), // outro período
          _tx(DateTime(2027, 1, 5), 999,
              billId: 'phone', status: TransactionStatus.pending),
          _tx(DateTime(2027, 1, 6), 5000), // sem conta fixa
        ],
        month: DateTime(2027, 1),
        startDay: 25,
      );
      expect(list.map((s) => s.bill.id), ['salary', 'phone', 'rent']);
      final rent = list.firstWhere((s) => s.bill.id == 'rent');
      expect(rent.paid, 150000);
      expect(rent.isPaid, isTrue);
      expect(rent.difference, 0);
      final phone = list.firstWhere((s) => s.bill.id == 'phone');
      expect(phone.isPaid, isFalse, reason: 'pendente não conta como pago');
    });

    test('contas inativas ficam de fora', () {
      final list = billStatusFor(
        bills: [_rent.copyWith(active: false)],
        transactions: const [],
        month: DateTime(2027, 1),
        startDay: 1,
      );
      expect(list, isEmpty);
    });

    test('atrasada só quando em aberto e com vencimento passado', () {
      final s = billStatusFor(
        bills: const [_rent],
        transactions: const [],
        month: DateTime(2027, 1),
        startDay: 1,
      ).single;
      expect(s.isOverdue(DateTime(2027, 1, 10)), isFalse);
      expect(s.isOverdue(DateTime(2027, 1, 11)), isTrue);
    });
  });

  group('buildAnnualSummary', () {
    test('separa os 12 períodos e calcula entradas, saídas e sobra', () {
      final s = buildAnnualSummary(
        bills: const [_rent, _salary],
        transactions: [
          // 25/12/2026 entra no período de janeiro/2027.
          _tx(DateTime(2026, 12, 26), 800000,
              type: TransactionType.income, billId: 'salary'),
          _tx(DateTime(2027, 1, 10), 150000, billId: 'rent'),
          _tx(DateTime(2027, 1, 26), 140000, billId: 'rent'), // fevereiro
          _tx(DateTime(2027, 1, 12), 10000,
              type: TransactionType.transfer), // ignorada
        ],
        year: 2027,
        startDay: 25,
      );
      expect(s.periods, hasLength(12));
      expect(s.periods[0].income, 800000);
      expect(s.periods[0].expense, 150000);
      expect(s.periods[0].balance, 650000);
      expect(s.periods[1].paidByBill['rent'], 140000);
      expect(s.paidInYear('rent'), 290000);
      expect(s.totalBalance, 800000 - 290000);
      expect(s.expectedIncomePerMonth, 800000);
      expect(s.expectedExpensePerMonth, 150000);
      expect(s.bills.first.id, 'salary', reason: 'receitas primeiro');
    });
  });

  group('forma de pagamento', () {
    final auto = _rent.copyWith(payment: BillPayment.autoDebit);
    BillStatus status(FixedBill b, {int paid = 0}) =>
        BillStatus(bill: b, paid: paid, dueDate: DateTime(2027, 1, 10));

    test('grava e lê; conta antiga sem o campo é manual', () {
      final map = auto.toMap()..remove('updatedAt');
      expect(map['payment'], 'autoDebit');
      expect(FixedBill.fromMap('rent', map).payment, BillPayment.autoDebit);
      map.remove('payment');
      expect(FixedBill.fromMap('rent', map).payment, BillPayment.manual);
    });

    test('automática não atrasa: pede confirmação a partir do vencimento', () {
      final after = DateTime(2027, 1, 11, 9);
      expect(status(_rent).isOverdue(after), isTrue);
      expect(status(_rent).awaitsConfirmation(after), isFalse);
      expect(status(auto).isOverdue(after), isFalse);
      expect(status(auto).awaitsConfirmation(after), isTrue);
      expect(status(auto).awaitsConfirmation(DateTime(2027, 1, 10, 8)), isTrue);
      expect(status(auto).awaitsConfirmation(DateTime(2027, 1, 9)), isFalse);
      expect(status(auto, paid: 150000).awaitsConfirmation(after), isFalse);
    });

    test('aviso diz que é débito automático ou programado', () {
      final r = billReminders([
        status(auto),
        status(_rent.copyWith(payment: BillPayment.scheduled)),
      ]);
      expect(r.map((x) => x.title), [
        'Débito automático hoje: Aluguel',
        'Pagamento programado hoje: Aluguel',
      ]);
      expect(r.first.body, contains('Confira o saldo'));
    });
  });

  group('billReminders', () {
    test('só despesas em aberto com vencimento, em ordem de data', () {
      final statuses = billStatusFor(
        bills: const [_rent, _phone, _salary],
        transactions: [_tx(DateTime(2027, 1, 9), 150000, billId: 'rent')],
        month: DateTime(2027, 1),
        startDay: 25,
      );
      final r = billReminders(statuses);
      expect(r, hasLength(1), reason: 'aluguel pago e salário é receita');
      expect(r.single.title, 'Vence hoje: Telefone');
      expect(r.single.date, DateTime(2026, 12, 28));
      expect(r.single.body, contains('80,00'));
    });
  });
}
