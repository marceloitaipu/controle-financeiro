// A subcategoria acompanha o lançamento sem mexer em saldo nem em valores.

import 'package:controle_financeiro/features/fixed_bills/data/fixed_bill_datasource.dart';
import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill.dart';
import 'package:controle_financeiro/features/transactions/data/datasources/transaction_remote_datasource.dart';
import 'package:controle_financeiro/features/transactions/data/models/transaction_model.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:controle_financeiro/features/categories/domain/entities/subcategory.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore db;
  late DocumentReference<Map<String, dynamic>> user;
  late TransactionRemoteDataSourceImpl ds;

  setUp(() async {
    db = FakeFirebaseFirestore();
    user = db.collection('users').doc('u');
    ds = TransactionRemoteDataSourceImpl(firestore: db);
    await user
        .collection('accounts')
        .doc('a')
        .set({'name': 'a', 'type': 'checking', 'balance': 10000});
  });

  Transaction tx({String id = '', String? sub, String category = 'm'}) =>
      Transaction(
        id: id,
        userId: 'u',
        type: TransactionType.expense,
        amount: 1500,
        date: DateTime(2026, 12, 26),
        description: 'Teste',
        accountId: 'a',
        categoryId: category,
        subcategoryId: sub,
        createdAt: DateTime(2026, 12, 26),
      );

  Future<int> balance() async =>
      (await user.collection('accounts').doc('a').get()).data()!['balance']
          as int;

  test('lançamento antigo ganha e perde subcategoria sem mudar o saldo',
      () async {
    final old = await ds.createTransaction(TransactionModel.fromEntity(tx()));
    final ref = user.collection('transactions').doc(old.id);
    final before = (await ref.get()).data()!;
    expect(before, isNot(contains('subcategoryId')));
    expect(await balance(), 8500);

    var previous = TransactionModel.fromFirestore(await ref.get());
    await ds.updateTransaction(
      TransactionModel.fromEntity(tx(id: old.id, sub: 'm_agua')),
      previous,
    );
    var after = (await ref.get()).data()!;
    expect(after['subcategoryId'], 'm_agua');
    for (final field in ['amount', 'date', 'description', 'categoryId']) {
      expect(after[field], before[field]);
    }
    expect(await balance(), 8500);

    previous = TransactionModel.fromFirestore(await ref.get());
    await ds.updateTransaction(
      TransactionModel.fromEntity(tx(id: old.id)),
      previous,
    );
    after = (await ref.get()).data()!;
    expect(after['subcategoryId'], isNull);
    expect(await balance(), 8500);
  });

  test('subcategoria de outra categoria não é gravada', () async {
    final saved = await ds
        .createTransaction(TransactionModel.fromEntity(tx(sub: 'l_cinema')));
    expect(
      (await user.collection('transactions').doc(saved.id).get())
          .data()!['subcategoryId'],
      isNull,
    );
  });

  test('filtro por subcategoria e por "sem subcategoria"', () async {
    await ds.createTransactionsBatch([
      for (final sub in ['m_agua', 'm_luz', null])
        TransactionModel.fromEntity(tx(sub: sub)),
    ]);
    Future<List<String?>> find(String? sub) async => [
          for (final t in await ds
              .watchTransactions(
                'u',
                filter: TransactionFilter(categoryId: 'm', subcategoryId: sub),
              )
              .first)
            t.toEntity().subcategoryId,
        ];
    expect(await find(null), hasLength(3));
    expect(await find('m_agua'), ['m_agua']);
    expect(await find(Subcategory.none), [null]);
  });

  test('conta fixa automática leva a subcategoria', () async {
    final bill = FixedBill(
      id: 'b',
      name: 'Aluguel',
      type: TransactionType.expense,
      categoryId: 'm',
      subcategoryId: 'm_aluguel',
      expectedAmount: 2500,
      dueDay: 25,
      accountId: 'a',
      payment: BillPayment.autoDebit,
      autoFrom: DateTime(2026, 12, 24),
    );
    expect(FixedBill.fromMap('b', bill.toMap()).subcategoryId, 'm_aluguel');
    await user.collection('fixed_bills').doc('b').set(bill.toMap());
    await FixedBillDataSource(db, 'u').launchAutomatic(
      bill,
      month: DateTime(2026, 12),
      due: DateTime(2026, 12, 25),
      startDay: 25,
    );
    final [launched] = (await user.collection('transactions').get()).docs;
    expect(launched['subcategoryId'], 'm_aluguel');
    expect(await balance(), 7500);
  });
}
