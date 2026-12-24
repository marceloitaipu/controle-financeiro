// Totais do mês, orçamentos e relatórios acompanham os lançamentos em tempo
// real e contam só o que devem.

import 'dart:async';

import 'package:controle_financeiro/features/budgets/domain/entities/budget.dart';
import 'package:controle_financeiro/features/budgets/presentation/providers/budget_providers.dart';
import 'package:controle_financeiro/features/reports/presentation/providers/report_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:controle_financeiro/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_financeiro/shared/providers/shared_preferences_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo extends Mock implements TransactionRepository {}

Transaction _tx(int amount,
        {TransactionStatus status = TransactionStatus.completed,
        TransactionType type = TransactionType.expense}) =>
    Transaction(
      id: '$amount',
      userId: 'u',
      type: type,
      amount: amount,
      date: DateTime(2026, 12, 26),
      description: '',
      accountId: 'a',
      categoryId: 'c',
      status: status,
      createdAt: DateTime(2026),
    );

void main() {
  late ProviderContainer container;
  late StreamController<List<Transaction>> stream;
  late _Repo repo;

  setUpAll(() => registerFallbackValue(const TransactionFilter()));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = _Repo();
    stream = StreamController.broadcast();
    when(() => repo.watchTransactions(filter: any(named: 'filter')))
        .thenAnswer((_) => stream.stream);
    container = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      sharedPreferencesProvider
          .overrideWithValue(await SharedPreferences.getInstance()),
    ]);
    addTearDown(container.dispose);
    addTearDown(stream.close);
  });

  test('total do mês muda quando chega um lançamento novo', () async {
    final month = DateTime(2026, 12);
    container.listen(monthlyExpenseProvider(month), (_, __) {});
    stream.add([_tx(100)]);
    await pumpEventQueue();
    expect(container.read(monthlyExpenseProvider(month)).value, 100);

    stream.add([
      _tx(100),
      _tx(50),
      _tx(7, status: TransactionStatus.pending),
      _tx(9, type: TransactionType.transfer),
    ]);
    await pumpEventQueue();
    expect(container.read(monthlyExpenseProvider(month)).value, 150);
  });

  test('relatório personalizado vai até o fim do último dia', () {
    container.listen(reportFilterProvider, (_, __) {});
    container
        .read(reportFilterProvider.notifier)
        .setCustomRange(DateTime(2026, 12, 1), DateTime(2026, 12, 24));
    expect(container.read(reportFilterProvider).dateRange.$2,
        DateTime(2026, 12, 24, 23, 59, 59));
  });

  test('evolução do relatório soma por período financeiro', () async {
    container.listen(reportFilterProvider, (_, __) {});
    container
        .read(reportFilterProvider.notifier)
        .setCustomRange(DateTime(2026, 11, 25), DateTime(2027, 1, 24));
    container.listen(reportEvolutionProvider, (_, __) {});
    await pumpEventQueue();
    stream.add([_tx(100)]);
    final evolution = await container.read(reportEvolutionProvider.future);
    expect(evolution.map((e) => (e.month, e.expense)), [
      (DateTime(2026, 11), 0),
      (DateTime(2026, 12), 100),
    ]);
  });

  test('gasto do orçamento ignora canceladas', () {
    final budget = Budget(
      id: 'b',
      userId: 'u',
      categoryId: 'c',
      amount: 1000,
      period: BudgetPeriod.monthly,
      startDate: DateTime(2026, 12),
      createdAt: DateTime(2026),
    );
    expect(
      budgetSpent(budget,
          [_tx(10), _tx(5, status: TransactionStatus.cancelled)]),
      10,
    );
  });
}
