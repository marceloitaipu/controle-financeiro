import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/categories/domain/entities/subcategory.dart';
import 'package:controle_financeiro/features/reports/presentation/providers/report_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Category _category(String id, String name) => Category(
      id: id,
      userId: 'u',
      name: name,
      type: CategoryType.expense,
      iconCodePoint: 1,
      iconFontFamily: 'MaterialIcons',
      colorHex: '#EF5350',
      createdAt: DateTime(2026),
    );

Subcategory _sub(String categoryId, String key, String name) => Subcategory(
      id: Subcategory.idFor(categoryId, key),
      userId: 'u',
      categoryId: categoryId,
      name: name,
      iconCodePoint: 1,
      createdAt: DateTime(2026),
    );

Transaction _tx(
  int amount, {
  String? category = 'm',
  String? sub,
  TransactionType type = TransactionType.expense,
}) =>
    Transaction(
      id: '$amount',
      userId: 'u',
      type: type,
      amount: amount,
      date: DateTime(2026, 12, 26),
      description: '',
      accountId: 'a',
      categoryId: category,
      subcategoryId: sub,
      createdAt: DateTime(2026),
    );

void main() {
  final lookup = CategoryLookup(
    [_category('m', 'Moradia'), _category('l', 'Lazer')],
    [
      _sub('m', 'aluguel', 'Aluguel'),
      _sub('m', 'energia', 'Energia'),
      _sub('m', 'agua', 'Água'),
      _sub('m', 'manutencao', 'Manutenção residencial'),
    ],
  );

  test('Moradia é a soma das subcategorias, sem contar em dobro', () {
    final [moradia] = groupExpenses([
      _tx(250000, sub: 'm_aluguel'),
      _tx(30000, sub: 'm_energia'),
      _tx(15000, sub: 'm_agua'),
      _tx(55000, sub: 'm_manutencao'),
    ], lookup);

    expect(moradia.total, 350000);
    expect(moradia.percentage, 1);
    expect(
      {for (final c in moradia.children) c.categoryName: c.total},
      {
        'Aluguel': 250000,
        'Manutenção residencial': 55000,
        'Energia': 30000,
        'Água': 15000,
      },
    );
  });

  test('sem subcategoria, órfãos e transferências', () {
    final transactions = [
      _tx(100, sub: 'm_aluguel'),
      _tx(20),
      _tx(3, sub: 'm_apagada'),
      _tx(50, category: 'l'),
      _tx(7, category: null),
      _tx(8, category: 'apagada', sub: 'apagada_x'),
      _tx(999, type: TransactionType.transfer),
      _tx(999, type: TransactionType.income),
    ];
    final groups = groupExpenses(transactions, lookup);
    expect({for (final g in groups) g.categoryName: g.total},
        {'Moradia': 123, 'Lazer': 50, 'Sem categoria': 15});
    expect(groups.first.children.map((c) => (c.categoryName, c.total)),
        [('Aluguel', 100), ('Sem subcategoria', 23)]);
    expect(groups[1].children, isEmpty);

    // Cada total abre exatamente os lançamentos que o formam.
    for (final group in groups) {
      for (final item in [group, ...group.children]) {
        final target = ReportTarget.of(item, const ReportFilterState());
        final sum = transactions
            .where((t) => target.matches(t, lookup))
            .fold(0, (s, t) => s + t.amount);
        expect(sum, item.total, reason: item.categoryName);
      }
    }
  });

  test('comparação inclui o que só existe num dos períodos', () {
    final result = compareExpenses(
      [_tx(300)],
      [_tx(100), _tx(40, category: 'l')],
      lookup,
    );
    expect(
      [for (final r in result) (r.item.categoryName, r.current, r.previous)],
      [('Moradia', 300, 100), ('Lazer', 0, 40)],
    );
  });

  test('comparação por subcategoria quando só um período tem', () {
    final now = [_tx(300, sub: 'm_agua'), _tx(20)];
    final before = [_tx(100)];
    expect(
      [
        for (final r
            in compareExpenses(now, before, lookup, bySubcategory: true))
          (r.item.categoryName, r.current, r.previous),
      ],
      [('Água', 300, 0), ('Sem subcategoria', 20, 100)],
    );
    final [only] =
        compareExpenses([_tx(20)], before, lookup, bySubcategory: true);
    expect((only.item.categoryName, only.previous), ('Moradia', 100));
  });

  test('período anterior segue o ciclo de 25 a 24', () {
    final (start, end) = ReportPeriod.thisMonth.previousRange(
      null,
      null,
      startDay: 25,
    );
    final (current, _) =
        ReportPeriod.thisMonth.dateRange(null, null, startDay: 25);
    expect(start.day, 25);
    expect(end.day, 24);
    expect(end.add(const Duration(seconds: 1)), current);

    for (final p in ReportPeriod.values) {
      final (from, to) = p.dateRange(
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 20, 23, 59, 59),
        startDay: 25,
      );
      final (previousFrom, previousTo) = p.previousRange(
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 20, 23, 59, 59),
        startDay: 25,
      );
      expect(previousTo, from.subtract(const Duration(seconds: 1)),
          reason: p.name);
      expect(previousFrom.isBefore(previousTo), isTrue);
      if (p == ReportPeriod.custom) {
        expect(previousFrom, DateTime(2026, 12));
        expect(to.day, 20);
      }
    }
  });

  test('trocar ou tirar a categoria tira a subcategoria', () {
    const filter = ReportFilterState();
    final both = filter.withCategory('m', 'm_agua');
    expect(both.subcategoryId, 'm_agua');
    expect(both.copyWith(accountId: 'a').subcategoryId, 'm_agua');
    expect(both.withCategory('l').subcategoryId, isNull);
    expect(both.withCategory(null).subcategoryId, isNull);
  });
}
