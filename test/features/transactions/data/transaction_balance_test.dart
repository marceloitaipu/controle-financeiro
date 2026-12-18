// test/features/transactions/data/transaction_balance_test.dart
//
// Saldo das contas ao criar, editar e apagar transações: só transações
// concluídas mexem no saldo, e documentos antigos (sem balanceApplied)
// continuam sendo revertidos corretamente.

import 'package:controle_financeiro/features/transactions/data/datasources/transaction_remote_datasource.dart';
import 'package:controle_financeiro/features/transactions/data/models/transaction_model.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

const _uid = 'u-1';

void main() {
  late FakeFirebaseFirestore firestore;
  late TransactionRemoteDataSourceImpl ds;

  Future<void> seedAccount(String id, int balance) => firestore
      .collection('users')
      .doc(_uid)
      .collection('accounts')
      .doc(id)
      .set({'name': id, 'type': 'checking', 'balance': balance});

  Future<int> balanceOf(String id) async {
    final snap = await firestore
        .collection('users')
        .doc(_uid)
        .collection('accounts')
        .doc(id)
        .get();
    return snap.data()!['balance'] as int;
  }

  Future<TransactionModel> stored(String id) async {
    final snap = await firestore
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .doc(id)
        .get();
    return TransactionModel.fromFirestore(snap);
  }

  TransactionModel tx({
    String id = '',
    TransactionType type = TransactionType.expense,
    int amount = 1000,
    TransactionStatus status = TransactionStatus.completed,
    String accountId = 'a1',
    String? destinationAccountId,
  }) =>
      TransactionModel.fromEntity(Transaction(
        id: id,
        userId: _uid,
        type: type,
        amount: amount,
        date: DateTime(2027, 1, 10),
        description: 'teste',
        accountId: accountId,
        destinationAccountId: destinationAccountId,
        status: status,
        createdAt: DateTime(2027, 1, 10),
      ));

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    ds = TransactionRemoteDataSourceImpl(firestore: firestore);
    await seedAccount('a1', 10000);
    await seedAccount('a2', 0);
  });

  test('despesa concluída desconta do saldo', () async {
    final saved = await ds.createTransaction(tx());
    expect(await balanceOf('a1'), 9000);
    expect((await stored(saved.id)).balanceApplied, isTrue);
  });

  test('despesa pendente não mexe no saldo', () async {
    final saved =
        await ds.createTransaction(tx(status: TransactionStatus.pending));
    expect(await balanceOf('a1'), 10000);
    expect((await stored(saved.id)).balanceApplied, isFalse);
  });

  test('pendente que vira concluída passa a descontar', () async {
    final saved =
        await ds.createTransaction(tx(status: TransactionStatus.pending));
    final old = await stored(saved.id);
    await ds.updateTransaction(
      TransactionModel.fromEntity(
          old.toEntity().copyWith(status: TransactionStatus.completed)),
      old,
    );
    expect(await balanceOf('a1'), 9000);
  });

  test('concluída que é cancelada devolve o valor', () async {
    final saved = await ds.createTransaction(tx());
    final old = await stored(saved.id);
    await ds.updateTransaction(
      TransactionModel.fromEntity(
          old.toEntity().copyWith(status: TransactionStatus.cancelled)),
      old,
    );
    expect(await balanceOf('a1'), 10000);
  });

  test('apagar pendente não mexe no saldo', () async {
    final saved =
        await ds.createTransaction(tx(status: TransactionStatus.pending));
    await ds.deleteTransaction(await stored(saved.id));
    expect(await balanceOf('a1'), 10000);
  });

  test('documento antigo sem balanceApplied é revertido ao apagar', () async {
    // Gravado pela versão anterior: pendente, mas já descontado do saldo.
    await firestore
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .doc('old')
        .set(tx(id: 'old', status: TransactionStatus.pending)
            .toFirestore()
          ..remove('balanceApplied'));
    await seedAccount('a1', 9000);

    final old = await stored('old');
    expect(old.balanceApplied, isTrue);
    await ds.deleteTransaction(old);
    expect(await balanceOf('a1'), 10000);
  });

  test('transferência move o valor entre contas e edição ajusta', () async {
    final saved = await ds.createTransaction(tx(
      type: TransactionType.transfer,
      amount: 3000,
      destinationAccountId: 'a2',
    ));
    expect(await balanceOf('a1'), 7000);
    expect(await balanceOf('a2'), 3000);

    final old = await stored(saved.id);
    await ds.updateTransaction(
      TransactionModel.fromEntity(old.toEntity().copyWith(amount: 5000)),
      old,
    );
    expect(await balanceOf('a1'), 5000);
    expect(await balanceOf('a2'), 5000);
  });

  test('trocar a conta reverte na antiga e aplica na nova', () async {
    final saved = await ds.createTransaction(tx(type: TransactionType.income));
    final old = await stored(saved.id);
    await ds.updateTransaction(
      TransactionModel.fromEntity(old.toEntity().copyWith(accountId: 'a2')),
      old,
    );
    expect(await balanceOf('a1'), 10000);
    expect(await balanceOf('a2'), 1000);
  });

  test('compra no cartão (sem conta) não mexe em saldo', () async {
    final saved = await ds.createTransaction(tx(accountId: ''));
    expect(await balanceOf('a1'), 10000);
    expect((await stored(saved.id)).balanceApplied, isFalse);
  });
}
