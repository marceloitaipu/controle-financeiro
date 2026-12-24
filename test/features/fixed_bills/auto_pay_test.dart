// Lançamento automático na data: contas fixas em débito automático ou
// programadas, e transações pendentes com "Marcar como paga na data".

import 'package:controle_financeiro/features/fixed_bills/data/fixed_bill_datasource.dart';
import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill.dart';
import 'package:controle_financeiro/features/fixed_bills/presentation/providers/auto_pay_provider.dart';
import 'package:controle_financeiro/features/fixed_bills/presentation/providers/fixed_bill_providers.dart';
import 'package:controle_financeiro/features/transactions/data/datasources/transaction_remote_datasource.dart';
import 'package:controle_financeiro/features/transactions/data/models/transaction_model.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/shared/providers/firebase_providers.dart';
import 'package:controle_financeiro/shared/providers/shared_preferences_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Datasource em que todo lançamento falha, como sem conexão.
class _AlwaysFails implements FixedBillDataSource {
  _AlwaysFails(FakeFirebaseFirestore f) : _real = FixedBillDataSource(f, 'u');

  final FixedBillDataSource _real;
  final dues = <DateTime>{};

  @override
  Stream<List<FixedBill>> watchBills() => _real.watchBills();

  @override
  Future<bool> launchAutomatic(
    FixedBill bill, {
    required DateTime month,
    required DateTime due,
    required int startDay,
  }) async {
    dues.add(due);
    throw Exception('sem conexão');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore firestore;
  late DocumentReference<Map<String, dynamic>> user;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    user = firestore.collection('users').doc('u');
    await user
        .collection('accounts')
        .doc('a')
        .set({'name': 'a', 'type': 'checking', 'balance': 1000000});
  });

  FixedBill bill({
    int? dueDay = 25,
    int amount = 150000,
    BillPayment payment = BillPayment.autoDebit,
    DateTime? from,
    DateTime? start,
    DateTime? end,
    bool active = true,
  }) =>
      FixedBill(
        id: 'b',
        name: 'Escola',
        type: TransactionType.expense,
        expectedAmount: amount,
        dueDay: dueDay,
        payment: payment,
        active: active,
        startMonth: start,
        endMonth: end,
        autoFrom: from,
      );

  Future<int> balance() async =>
      (await user.collection('accounts').doc('a').get()).data()!['balance']
          as int;
  Future<List<TransactionModel>> txs() async =>
      (await user.collection('transactions').get())
          .docs
          .map(TransactionModel.fromFirestore)
          .toList();
  Future<void> put(FixedBill b) =>
      user.collection('fixed_bills').doc(b.id).set(b.toMap());
  Future<FixedBill> stored() async {
    final d = await user.collection('fixed_bills').doc('b').get();
    return FixedBill.fromMap(d.id, d.data()!);
  }

  group('vencimentos automáticos', () {
    final from = DateTime(2026, 12, 24);

    test('nada na véspera; vence no próprio dia', () {
      final b = bill(from: from);
      expect(b.automaticDues(DateTime(2026, 12, 24), 25), isEmpty);
      expect(b.automaticDues(DateTime(2026, 12, 25), 25), [
        (month: DateTime(2026, 12), due: DateTime(2026, 12, 25)),
      ]);
    });

    test('recupera os meses em que o app ficou fechado', () {
      expect(
        bill(from: from, dueDay: 19)
            .automaticDues(DateTime(2027, 2, 20), 25)
            .map((d) => d.due),
        [DateTime(2027, 1, 19), DateTime(2027, 2, 19)],
      );
    });

    test('respeita os meses da conta', () {
      expect(
        bill(
          from: from,
          dueDay: 19,
          start: DateTime(2026, 12),
          end: DateTime(2026, 12),
        ).automaticDues(DateTime(2027, 3, 1), 25).map((d) => d.due),
        [DateTime(2027, 1, 19)],
      );
    });

    test('manual, inativa, sem dia ou sem início não lança', () {
      final day = DateTime(2027, 1, 30);
      for (final b in [
        bill(from: from, payment: BillPayment.manual),
        bill(from: from, active: false),
        bill(from: from, dueDay: null),
        bill(),
      ]) {
        expect(b.automaticDues(day, 25), isEmpty);
      }
    });
  });

  group('launchAutomatic', () {
    final due = DateTime(2026, 12, 25);
    late FixedBillDataSource ds;
    setUp(() => ds = FixedBillDataSource(firestore, 'u'));

    Future<bool> launch(FixedBill b) => ds.launchAutomatic(b,
        month: DateTime(2026, 12), due: due, startDay: 25);

    test('lança uma vez, desconta do saldo e não repete', () async {
      final b = bill(from: due);
      await put(b);
      expect(await launch(b), isTrue);
      expect(await launch(b), isFalse);

      final t = (await txs()).single;
      expect(t.fixedBillId, 'b');
      expect(t.date, due);
      expect(t.status, TransactionStatus.completed);
      expect(t.balanceApplied, isTrue);
      expect(await balance(), 1000000 - 150000);
    });

    test('apagado pela pessoa, não volta', () async {
      final b = bill(from: due);
      await put(b);
      await launch(b);
      await TransactionRemoteDataSourceImpl(firestore: firestore)
          .deleteTransaction((await txs()).single);
      expect(await balance(), 1000000);
      expect(await launch(b), isFalse);
      expect(await txs(), isEmpty);
      expect((await stored()).automaticDues(due, 25), isEmpty);
    });

    test('não duplica um lançamento feito à mão com o mesmo nome', () async {
      final b = bill(from: due);
      await put(b);
      await TransactionRemoteDataSourceImpl(firestore: firestore)
          .createTransaction(TransactionModel.fromEntity(Transaction(
        id: '',
        userId: 'u',
        type: TransactionType.expense,
        amount: 150000,
        date: due,
        description: 'escola ',
        accountId: 'a',
        status: TransactionStatus.pending,
        createdAt: due,
      )));
      expect(await launch(b), isFalse);
      expect(await txs(), hasLength(1));
      expect(await balance(), 1000000);
    });

    test('sem valor ou com várias contas, espera a pessoa confirmar',
        () async {
      final noAmount = bill(from: due, amount: 0);
      await put(noAmount);
      expect(await launch(noAmount), isFalse);

      await user.collection('accounts').doc('a2').set({'balance': 0});
      final b = bill(from: due);
      await put(b);
      expect(await launch(b), isFalse);
      expect(await txs(), isEmpty);
      expect((await stored()).autoFrom, due);
    });

    test('salvar a conta conta de hoje em diante', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await ds.save(bill());
      expect((await stored()).autoFrom, today);
      final later = today.add(const Duration(days: 40));
      await ds.save(bill(from: later));
      expect((await stored()).autoFrom, later);
    });
  });

  group('completeIfDue', () {
    late TransactionRemoteDataSourceImpl ds;
    setUp(() => ds = TransactionRemoteDataSourceImpl(firestore: firestore));

    Future<String> pending({bool auto = true}) async =>
        (await ds.createTransaction(TransactionModel.fromEntity(Transaction(
          id: '',
          userId: 'u',
          type: TransactionType.expense,
          amount: 150000,
          // Com hora: vale o dia, não a hora.
          date: DateTime(2026, 12, 25, 18),
          description: 'Escola',
          accountId: 'a',
          status: TransactionStatus.pending,
          autoComplete: auto,
          createdAt: DateTime(2026, 12, 24),
        ))))
            .id;

    test('vira paga só quando o dia chega, uma vez', () async {
      final id = await pending();
      expect(await ds.completeIfDue('u', id, DateTime(2026, 12, 24)), isFalse);
      expect(await balance(), 1000000);
      expect(await ds.completeIfDue('u', id, DateTime(2026, 12, 25)), isTrue);
      expect(await ds.completeIfDue('u', id, DateTime(2026, 12, 25)), isFalse);
      expect(await balance(), 1000000 - 150000);
      final t = (await txs()).single;
      expect(t.status, TransactionStatus.completed);
      expect(t.balanceApplied, isTrue);
      expect(t.autoComplete, isFalse);

      await ds.deleteTransaction(t);
      expect(await balance(), 1000000);
    });

    test('pendente comum continua pendente', () async {
      final id = await pending(auto: false);
      expect(await ds.completeIfDue('u', id, DateTime(2027, 1, 1)), isFalse);
      expect((await txs()).single.status, TransactionStatus.pending);
    });
  });

  test('pagamento à mão avisa o lançamento automático', () async {
    final due = DateTime(2026, 12, 25);
    final b = bill(from: due);
    await put(b);
    await TransactionRemoteDataSourceImpl(firestore: firestore)
        .createTransaction(TransactionModel.fromEntity(Transaction(
      id: '',
      userId: 'u',
      type: TransactionType.expense,
      amount: 150000,
      date: due,
      description: 'Escola',
      accountId: 'a',
      fixedBillId: 'b',
      createdAt: due,
    )));
    final doc = await user.collection('fixed_bills').doc('b').get();
    expect(doc.data()![FixedBillDataSource.manualPaymentsField], 1);
    expect(
      await FixedBillDataSource(firestore, 'u').launchAutomatic(b,
          month: DateTime(2026, 12), due: due, startDay: 25),
      isFalse,
    );
    expect(await balance(), 1000000 - 150000);
  });

  test('falha em um vencimento não deixa o seguinte passar na frente',
      () async {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month - 2, now.day > 28 ? 28 : now.day);
    final source = _AlwaysFails(firestore);
    await put(bill(dueDay: from.day, from: from));
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(overrides: [
      firebaseFirestoreProvider.overrideWithValue(firestore),
      currentUserIdOrNullProvider.overrideWithValue('u'),
      fixedBillDataSourceProvider.overrideWithValue(source),
      sharedPreferencesProvider
          .overrideWithValue(await SharedPreferences.getInstance()),
    ]);
    addTearDown(container.dispose);
    container.listen(autoPayProvider, (_, __) {});
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(source.dues, {from});
    expect((await stored()).autoFrom, from);
  });

  test('ao abrir o app, lança o que venceu', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Uma conta antiga, ainda sem acompanhamento, que vence hoje.
    await put(bill(dueDay: today.day));
    await TransactionRemoteDataSourceImpl(firestore: firestore)
        .createTransaction(TransactionModel.fromEntity(Transaction(
      id: '',
      userId: 'u',
      type: TransactionType.expense,
      amount: 100,
      date: today,
      description: 'Seguro',
      accountId: 'a',
      status: TransactionStatus.pending,
      autoComplete: true,
      createdAt: today,
    )));

    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(overrides: [
      firebaseFirestoreProvider.overrideWithValue(firestore),
      currentUserIdOrNullProvider.overrideWithValue('u'),
      sharedPreferencesProvider
          .overrideWithValue(await SharedPreferences.getInstance()),
    ]);
    addTearDown(container.dispose);
    container.listen(autoPayProvider, (_, __) {});
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final all = await txs();
    expect(all, hasLength(2));
    expect(all.every((t) => t.status == TransactionStatus.completed), isTrue);
    expect(await balance(), 1000000 - 150000 - 100);
  });
}
