import 'package:controle_financeiro/features/accounts/data/datasources/account_remote_datasource.dart';
import 'package:controle_financeiro/features/accounts/data/models/account_model.dart';
import 'package:controle_financeiro/features/accounts/domain/balance_origin.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Account account({String? bankName}) => Account(
        id: 'a1',
        userId: 'u1',
        name: 'Conta',
        type: AccountType.checking,
        balance: 0,
        colorHex: '#1565C0',
        iconCodePoint: 1,
        iconFontFamily: 'MaterialIcons',
        bankName: bankName,
        includeInTotal: true,
        createdAt: DateTime(2026),
      );

  test('editar a conta não mexe no saldo e apaga o banco vazio', () async {
    final firestore = FakeFirebaseFirestore();
    final ds = AccountRemoteDataSourceImpl(firestore: firestore);
    await ds.createAccount(AccountModel.fromEntity(account(bankName: 'X')));
    await ds.adjustBalance('u1', 'a1', 5000);
    // Formulário aberto antes do lançamento: ainda traz saldo 0.
    await ds.updateAccount(AccountModel.fromEntity(account()));
    final saved = await ds.getAccountById('u1', 'a1');
    expect(saved.balance, 5000);
    expect(saved.bankName, isNull);
  });

  test('origem do saldo separa lançamentos do saldo inicial', () {
    Transaction tx(TransactionType type, int amount,
            {String from = 'a1', String? to, bool applied = true}) =>
        Transaction(
          id: '$type$amount',
          userId: 'u1',
          type: type,
          amount: amount,
          date: DateTime(2026, 12, 24),
          description: '',
          accountId: from,
          destinationAccountId: to,
          createdAt: DateTime(2026),
          balanceApplied: applied,
        );
    final o = BalanceOrigin.of(
      accountId: 'a1',
      balance: 1000,
      transactions: [
        tx(TransactionType.income, 700),
        tx(TransactionType.expense, 200),
        tx(TransactionType.transfer, 300, from: 'a2', to: 'a1'),
        tx(TransactionType.transfer, 100, to: 'a2'),
        tx(TransactionType.income, 9999, applied: false),
      ],
    );
    expect((o.income, o.expense, o.transfers, o.outside), (700, 200, 200, 1));
    expect(o.initial, 300);
  });
}
