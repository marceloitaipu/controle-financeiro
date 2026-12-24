// lib/features/accounts/domain/balance_origin.dart

import '../../transactions/domain/entities/transaction.dart';

/// De onde vem o saldo de uma conta: o que os lançamentos somaram e tiraram
/// e o que sobra como saldo inicial.
final class BalanceOrigin {
  const BalanceOrigin({
    required this.balance,
    required this.income,
    required this.expense,
    required this.transfers,
    required this.outside,
  });

  /// Calcula a origem de [balance] a partir de [transactions].
  factory BalanceOrigin.of({
    required String accountId,
    required int balance,
    required List<Transaction> transactions,
  }) {
    var income = 0, expense = 0, transfers = 0, outside = 0;
    for (final t in transactions) {
      if (!t.balanceApplied) {
        if (t.status == TransactionStatus.completed) outside++;
        continue;
      }
      switch (t.type) {
        case TransactionType.income:
          income += t.amount;
        case TransactionType.expense:
          expense += t.amount;
        case TransactionType.transfer:
          if (t.accountId == accountId) transfers -= t.amount;
          if (t.destinationAccountId == accountId) transfers += t.amount;
      }
    }
    return BalanceOrigin(
      balance: balance,
      income: income,
      expense: expense,
      transfers: transfers,
      outside: outside,
    );
  }

  /// Saldo atual gravado na conta, em centavos.
  final int balance;

  final int income;
  final int expense;

  /// Transferências recebidas menos as enviadas.
  final int transfers;

  /// Lançamentos concluídos que não entram no saldo (importados da planilha).
  final int outside;

  /// O que não veio de lançamentos: saldo digitado ao criar a conta e
  /// correções manuais.
  int get initial => balance - income + expense - transfers;
}
