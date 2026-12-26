import 'package:controle_financeiro/features/budgets/domain/entities/budget.dart';
import 'package:controle_financeiro/features/budgets/presentation/providers/budget_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Budget _budget(
  int amount, {
  String category = 'm',
  String? sub,
  BudgetPeriod period = BudgetPeriod.monthly,
}) =>
    Budget(
      id: '$category$sub',
      userId: 'u',
      categoryId: category,
      subcategoryId: sub,
      amount: amount,
      period: period,
      startDate: DateTime(2026),
      createdAt: DateTime(2026),
    );

Transaction _tx(int amount, {String category = 'm', String? sub}) =>
    Transaction(
      id: '$amount',
      userId: 'u',
      type: TransactionType.expense,
      amount: amount,
      date: DateTime(2026),
      description: '',
      accountId: 'a',
      categoryId: category,
      subcategoryId: sub,
      createdAt: DateTime(2026),
    );

void main() {
  final transactions = [
    _tx(100, sub: 'm_agua'),
    _tx(30, sub: 'm_luz'),
    _tx(5),
    _tx(40, category: 'l', sub: 'l_cinema'),
  ];
  BudgetProgress progress(Budget b) =>
      BudgetProgress(budget: b, spentAmount: budgetSpent(b, transactions));

  test('categoria soma tudo; subcategoria, só a parte dela', () {
    expect(budgetSpent(_budget(1), transactions), 135);
    expect(budgetSpent(_budget(1, sub: 'm_agua'), transactions), 100);
  });

  test('totais não contam a subcategoria duas vezes', () {
    final items = [
      progress(_budget(500)),
      progress(_budget(200, sub: 'm_agua')),
      progress(_budget(50, sub: 'm_luz')),
      progress(_budget(900, sub: 'm_x', period: BudgetPeriod.weekly)),
      progress(_budget(60, category: 'l', sub: 'l_cinema')),
    ];
    expect(budgetTotals(items), (budgeted: 560, spent: 175));
    expect(subcategoryBudgetsTotal(items.first, items), 250);
    expect(subcategoryBudgetsTotal(items[1], items), 0);
  });

  test('alertas em 80% e em 100%', () {
    BudgetProgress at(int spent) =>
        BudgetProgress(budget: _budget(100), spentAmount: spent);
    expect(at(79).isAlert, isFalse);
    expect(at(80).isAlert, isTrue);
    expect(at(99).isLimitReached, isFalse);
    expect(at(100).isLimitReached, isTrue);
    expect(at(100).isOverBudget, isFalse);
    expect(at(101).isOverBudget, isTrue);
  });
}
