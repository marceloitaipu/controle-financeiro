// lib/features/reports/presentation/providers/report_providers.dart

import 'package:equatable/equatable.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../categories/domain/entities/subcategory.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../../core/theme/icon_registry.dart';
import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/month_start_day_provider.dart';

part 'report_providers.g.dart';

// ── Período do relatório ───────────────────────────────────────────────────

enum ReportPeriod { thisMonth, lastMonth, last3Months, last6Months, thisYear, custom }

extension ReportPeriodLabel on ReportPeriod {
  String get label => switch (this) {
        ReportPeriod.thisMonth => 'Este mês',
        ReportPeriod.lastMonth => 'Mês anterior',
        ReportPeriod.last3Months => 'Últimos 3 meses',
        ReportPeriod.last6Months => 'Últimos 6 meses',
        ReportPeriod.thisYear => 'Este ano',
        ReportPeriod.custom => 'Personalizado',
      };

  /// Intervalo do período, contado em períodos financeiros que começam
  /// no dia [startDay] (ver [FinancialPeriod]).
  (DateTime start, DateTime end) dateRange(
    DateTime? customStart,
    DateTime? customEnd, {
    int startDay = 1,
  }) {
    final current = FinancialPeriod.current(startDay);
    DateTime back(int n) => DateTime(current.year, current.month - n);
    final endCurrent = FinancialPeriod.end(current, startDay);
    return switch (this) {
      ReportPeriod.thisMonth => FinancialPeriod.range(current, startDay),
      ReportPeriod.lastMonth => FinancialPeriod.range(back(1), startDay),
      ReportPeriod.last3Months => (
          FinancialPeriod.start(back(2), startDay),
          endCurrent,
        ),
      ReportPeriod.last6Months => (
          FinancialPeriod.start(back(5), startDay),
          endCurrent,
        ),
      ReportPeriod.thisYear => (
          FinancialPeriod.start(DateTime(current.year, 1), startDay),
          FinancialPeriod.end(DateTime(current.year, 12), startDay),
        ),
      ReportPeriod.custom => (
          customStart ?? FinancialPeriod.start(current, startDay),
          customEnd ?? endCurrent,
        ),
    };
  }

  /// Período de mesmo tamanho imediatamente anterior, para comparação.
  (DateTime start, DateTime end) previousRange(
    DateTime? customStart,
    DateTime? customEnd, {
    int startDay = 1,
  }) {
    final (start, end) = dateRange(customStart, customEnd, startDay: startDay);
    if (this == ReportPeriod.custom) {
      final days = DateTime.utc(end.year, end.month, end.day)
              .difference(DateTime.utc(start.year, start.month, start.day))
              .inDays +
          1;
      return (
        DateTime(start.year, start.month, start.day - days),
        DateTime(start.year, start.month, start.day - 1, 23, 59, 59),
      );
    }
    final months = switch (this) {
      ReportPeriod.last3Months => 3,
      ReportPeriod.last6Months => 6,
      ReportPeriod.thisYear => 12,
      _ => 1,
    };
    final first = FinancialPeriod.monthOf(start, startDay);
    return (
      FinancialPeriod.start(DateTime(first.year, first.month - months), startDay),
      FinancialPeriod.end(DateTime(first.year, first.month - 1), startDay),
    );
  }
}

// ── Estado dos filtros do relatório ───────────────────────────────────────

final class ReportFilterState {
  const ReportFilterState({
    this.period = ReportPeriod.thisMonth,
    this.customStart,
    this.customEnd,
    this.categoryId,
    this.subcategoryId,
    this.accountId,
    this.monthStartDay = 1,
  });

  final ReportPeriod period;

  /// Dia de início do período financeiro (ver [FinancialPeriod]).
  final int monthStartDay;
  final DateTime? customStart;
  final DateTime? customEnd;
  final String? categoryId;

  /// Subcategoria de [categoryId], ou [Subcategory.none].
  final String? subcategoryId;
  final String? accountId;

  (DateTime start, DateTime end) get dateRange =>
      period.dateRange(customStart, customEnd, startDay: monthStartDay);

  (DateTime start, DateTime end) get previousRange =>
      period.previousRange(customStart, customEnd, startDay: monthStartDay);

  ReportFilterState copyWith({
    ReportPeriod? period,
    DateTime? customStart,
    DateTime? customEnd,
    String? accountId,
    bool clearAccount = false,
  }) =>
      ReportFilterState(
        period: period ?? this.period,
        customStart: customStart ?? this.customStart,
        customEnd: customEnd ?? this.customEnd,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        monthStartDay: monthStartDay,
      );

  /// Filtra por categoria e subcategoria; nulos tiram o filtro.
  ReportFilterState withCategory(String? categoryId, [String? subcategoryId]) =>
      ReportFilterState(
        period: period,
        customStart: customStart,
        customEnd: customEnd,
        categoryId: categoryId,
        subcategoryId: categoryId == null ? null : subcategoryId,
        accountId: accountId,
        monthStartDay: monthStartDay,
      );
}

// ── Notifier dos filtros ───────────────────────────────────────────────────

@riverpod
class ReportFilter extends _$ReportFilter {
  @override
  ReportFilterState build() =>
      ReportFilterState(monthStartDay: ref.watch(monthStartDayProvider));

  void setPeriod(ReportPeriod period) =>
      state = state.copyWith(period: period);

  void setCustomRange(DateTime start, DateTime end) => state = state.copyWith(
        period: ReportPeriod.custom,
        customStart: start,
        // O seletor devolve o último dia à meia-noite; vai até o fim dele.
        customEnd: DateTime(end.year, end.month, end.day, 23, 59, 59),
      );

  void setCategory(String? categoryId, [String? subcategoryId]) =>
      state = state.withCategory(categoryId, subcategoryId);

  void setAccountId(String? id) =>
      state = id == null ? state.copyWith(clearAccount: true) : state.copyWith(accountId: id);

  void reset() => state =
      ReportFilterState(monthStartDay: ref.read(monthStartDayProvider));
}

// ── Modelos de dados ──────────────────────────────────────────────────────

/// Chave das despesas sem categoria (ou de uma categoria já excluída).
const String kNoCategory = '_sem_categoria';

/// Total de despesas de uma categoria ou, em [children], de uma subcategoria.
final class CategoryExpense {
  const CategoryExpense({
    required this.categoryId,
    this.subcategoryId,
    required this.categoryName,
    required this.colorHex,
    required this.iconCodePoint,
    required this.iconFontFamily,
    required this.total,
    required this.percentage,
    required this.transactionCount,
    this.children = const [],
  });

  final String categoryId;

  /// Preenchida só nos itens de [children]; [Subcategory.none] reúne os
  /// lançamentos da categoria sem subcategoria.
  final String? subcategoryId;

  /// Nome da categoria ou, em [children], da subcategoria.
  final String categoryName;
  final String colorHex;
  final int iconCodePoint;
  final String iconFontFamily;
  final int total; // centavos
  /// Parte do total geral ou, em [children], do total da categoria.
  final double percentage;
  final int transactionCount;

  /// [total] dividido por subcategoria. Cada lançamento está em um só item,
  /// então a soma é sempre igual a [total]. Vazio se nenhum lançamento da
  /// categoria tem subcategoria.
  final List<CategoryExpense> children;
}

/// Em que categoria e subcategoria um lançamento é contado.
({String categoryId, String subcategoryId}) expenseBucket(
  Transaction t,
  CategoryLookup lookup,
) {
  final category = lookup.category(t.categoryId);
  final sub = lookup.subcategory(t.subcategoryId);
  return (
    categoryId: category?.id ?? kNoCategory,
    subcategoryId: category != null && sub?.categoryId == category.id
        ? sub!.id
        : Subcategory.none,
  );
}

/// Despesas de [transactions] por categoria e subcategoria, da maior para a
/// menor. Com [alwaysSplit], a categoria sem nenhuma subcategoria também vem
/// dividida, com um só item: "Sem subcategoria".
List<CategoryExpense> groupExpenses(
  Iterable<Transaction> transactions,
  CategoryLookup lookup, {
  bool alwaysSplit = false,
}) {
  final groups = <String, Map<String, List<int>>>{};
  for (final t in transactions) {
    if (t.type != TransactionType.expense) continue;
    final bucket = expenseBucket(t, lookup);
    ((groups[bucket.categoryId] ??= {})[bucket.subcategoryId] ??= [])
        .add(t.amount);
  }

  int sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);
  int byTotal(CategoryExpense a, CategoryExpense b) =>
      b.total.compareTo(a.total);
  final grandTotal =
      sum([for (final g in groups.values) ...g.values.expand((v) => v)]);

  return [
    for (final MapEntry(key: categoryId, value: bySub) in groups.entries)
      () {
        final category = lookup.category(categoryId);
        final total = sum(bySub.values.expand((v) => v));
        final onlyUnclassified =
            bySub.length == 1 && bySub.containsKey(Subcategory.none);
        return CategoryExpense(
          categoryId: categoryId,
          categoryName: category?.name ?? 'Sem categoria',
          colorHex: category?.colorHex ?? '#78909C',
          iconCodePoint:
              category?.iconCodePoint ?? IconRegistry.fallback.codePoint,
          iconFontFamily: category?.iconFontFamily ?? 'MaterialIcons',
          total: total,
          percentage: grandTotal > 0 ? total / grandTotal : 0,
          transactionCount: sum(bySub.values.map((v) => v.length)),
          children: [
            if (alwaysSplit || !onlyUnclassified)
              for (final MapEntry(key: subId, value: amounts) in bySub.entries)
                () {
                  final sub = lookup.subcategory(subId);
                  return CategoryExpense(
                    categoryId: categoryId,
                    subcategoryId: subId,
                    categoryName: sub?.name ?? 'Sem subcategoria',
                    colorHex: sub?.colorHexIn(category) ?? '#78909C',
                    iconCodePoint: sub?.iconCodePoint ??
                        IconRegistry.fallback.codePoint,
                    iconFontFamily: sub?.iconFontFamily ?? 'MaterialIcons',
                    total: sum(amounts),
                    percentage: total > 0 ? sum(amounts) / total : 0,
                    transactionCount: amounts.length,
                  );
                }(),
          ]..sort(byTotal),
        );
      }(),
  ]..sort(byTotal);
}

/// Despesa de uma categoria (ou subcategoria) agora e no período anterior.
final class ExpenseComparison {
  const ExpenseComparison({
    required this.item,
    required this.current,
    required this.previous,
  });

  /// De onde vêm nome, ícone e cor.
  final CategoryExpense item;
  final int current; // centavos
  final int previous; // centavos

  int get difference => current - previous;
}

final class ReportComparison {
  const ReportComparison({
    required this.items,
    required this.current,
    required this.previous,
    required this.range,
    required this.previousRange,
  });

  final List<ExpenseComparison> items;
  final int current; // centavos
  final int previous; // centavos
  final (DateTime, DateTime) range;
  final (DateTime, DateTime) previousRange;

  int get difference => current - previous;
}

/// Junta dois agrupamentos de despesas, mesmo quando um item só existe num
/// deles.
List<ExpenseComparison> _pairExpenses(
  List<CategoryExpense> current,
  List<CategoryExpense> previous,
) {
  String key(CategoryExpense e) => '${e.categoryId}|${e.subcategoryId}';
  final now = {for (final e in current) key(e): e};
  final before = {for (final e in previous) key(e): e};
  return [
    for (final k in {...now.keys, ...before.keys})
      ExpenseComparison(
        item: (now[k] ?? before[k])!,
        current: now[k]?.total ?? 0,
        previous: before[k]?.total ?? 0,
      ),
  ]..sort((a, b) {
      final byCurrent = b.current.compareTo(a.current);
      return byCurrent != 0 ? byCurrent : b.previous.compareTo(a.previous);
    });
}

/// Compara as despesas de dois períodos por categoria ou, com
/// [bySubcategory], por subcategoria. A divisão é a mesma nos dois: se só um
/// deles tem subcategorias, o outro aparece em "Sem subcategoria".
List<ExpenseComparison> compareExpenses(
  Iterable<Transaction> current,
  Iterable<Transaction> previous,
  CategoryLookup lookup, {
  bool bySubcategory = false,
}) {
  final split = bySubcategory &&
      [...current, ...previous].any((t) =>
          t.type == TransactionType.expense &&
          expenseBucket(t, lookup).subcategoryId != Subcategory.none);
  List<CategoryExpense> items(Iterable<Transaction> transactions) {
    final groups = groupExpenses(transactions, lookup, alwaysSplit: split);
    return split ? [for (final g in groups) ...g.children] : groups;
  }

  return _pairExpenses(items(current), items(previous));
}

/// O que mostrar de um agrupamento: as categorias ou, com o filtro numa
/// categoria, as subcategorias dela.
List<CategoryExpense> _visibleItems(
  List<CategoryExpense> groups,
  ReportFilterState filter,
) {
  if (filter.categoryId == null) return groups;
  final children = [for (final g in groups) ...g.children];
  return children.isEmpty ? groups : children;
}

final class MonthlyEvolution {
  const MonthlyEvolution({
    required this.month,
    required this.income,
    required this.expense,
    required this.balance,
  });

  final DateTime month;
  final int income;   // centavos
  final int expense;  // centavos
  final int balance;  // income - expense
}

final class ReportSummary {
  const ReportSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.transactionCount,
    required this.avgExpensePerDay,
    required this.biggestExpense,
  });

  final int totalIncome;
  final int totalExpense;
  final int balance;
  final int transactionCount;
  final int avgExpensePerDay;
  final int biggestExpense;
}

// ── Providers de dados ────────────────────────────────────────────────────

/// Transações concluídas do período, com os filtros aplicados.
///
/// Pendentes e canceladas ficam de fora, como no resumo da tela inicial.
@riverpod
Stream<List<Transaction>> reportTransactions(Ref ref) {
  final filter = ref.watch(reportFilterProvider);
  return _watchRange(ref, filter, filter.dateRange);
}

/// O mesmo que [reportTransactions], no período anterior.
@riverpod
Stream<List<Transaction>> reportPreviousTransactions(Ref ref) {
  final filter = ref.watch(reportFilterProvider);
  return _watchRange(ref, filter, filter.previousRange);
}

Stream<List<Transaction>> _watchRange(
  Ref ref,
  ReportFilterState filter,
  (DateTime, DateTime) range,
) =>
    ref.watch(transactionRepositoryProvider).watchTransactions(
          filter: TransactionFilter(
            startDate: range.$1,
            endDate: range.$2,
            categoryId: filter.categoryId,
            subcategoryId: filter.subcategoryId,
            accountId: filter.accountId,
            status: TransactionStatus.completed,
            limit: null,
          ),
        );

/// Dias de [start] a [end] que já chegaram em [now], contando hoje; ao menos
/// 1. A média diária de um período em curso não conta os dias que faltam.
int elapsedDays(DateTime start, DateTime end, DateTime now) {
  final last = now.isBefore(end) ? now : end;
  final days = DateTime.utc(last.year, last.month, last.day)
          .difference(DateTime.utc(start.year, start.month, start.day))
          .inDays +
      1;
  return days < 1 ? 1 : days;
}

/// Soma das despesas de [transactions] com data até o fim do dia de [now].
int spentUntil(Iterable<Transaction> transactions, DateTime now) {
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  return transactions
      .where((t) =>
          t.type == TransactionType.expense && t.date.isBefore(tomorrow))
      .fold(0, (total, t) => total + t.amount);
}

/// Resumo consolidado do período.
@riverpod
Future<ReportSummary> reportSummary(Ref ref) async {
  final txAsync = await ref.watch(reportTransactionsProvider.future);
  final filter = ref.watch(reportFilterProvider);
  final (start, end) = filter.dateRange;
  final now = DateTime.now();
  final days = elapsedDays(start, end, now);
  // A média usa só o que já foi gasto: despesa com data futura não entra,
  // porque os dias dela também não entram.
  final spentSoFar = spentUntil(txAsync, now);

  final income = txAsync
      .where((t) => t.type == TransactionType.income)
      .fold(0, (s, t) => s + t.amount);
  final expense = txAsync
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (s, t) => s + t.amount);
  final biggest = txAsync
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (max, t) => t.amount > max ? t.amount : max);

  return ReportSummary(
    totalIncome: income,
    totalExpense: expense,
    balance: income - expense,
    transactionCount: txAsync.length,
    avgExpensePerDay: spentSoFar ~/ days,
    biggestExpense: biggest,
  );
}

/// Despesas agrupadas por categoria, ou por subcategoria quando o filtro está
/// numa categoria.
@riverpod
Future<List<CategoryExpense>> reportByCategory(Ref ref) async {
  final lookup = ref.watch(categoryLookupProvider);
  final filter = ref.watch(reportFilterProvider);
  final transactions = await ref.watch(reportTransactionsProvider.future);
  return _visibleItems(groupExpenses(transactions, lookup), filter);
}

/// Subcategorias com as maiores despesas do período, em todas as categorias,
/// cada uma com o nome da categoria principal.
@riverpod
Future<List<(String, CategoryExpense)>> reportTopSubcategories(Ref ref) async {
  final lookup = ref.watch(categoryLookupProvider);
  final transactions = await ref.watch(reportTransactionsProvider.future);
  final items = [
    for (final category in groupExpenses(transactions, lookup))
      for (final sub in category.children)
        if (sub.subcategoryId != Subcategory.none) (category.categoryName, sub),
  ]..sort((a, b) => b.$2.total.compareTo(a.$2.total));
  return items.take(10).toList();
}

/// Despesas do período ao lado das do período anterior.
@riverpod
Future<ReportComparison> reportComparison(Ref ref) async {
  final lookup = ref.watch(categoryLookupProvider);
  final filter = ref.watch(reportFilterProvider);
  final currentFuture = ref.watch(reportTransactionsProvider.future);
  final previousFuture = ref.watch(reportPreviousTransactionsProvider.future);
  final current = await currentFuture;
  final previous = await previousFuture;
  return ReportComparison(
    items: compareExpenses(
      current,
      previous,
      lookup,
      bySubcategory: filter.categoryId != null,
    ),
    current: sumCompleted(current, TransactionType.expense),
    previous: sumCompleted(previous, TransactionType.expense),
    range: filter.dateRange,
    previousRange: filter.previousRange,
  );
}

/// Evolução mensal no período selecionado (mês a mês).
@riverpod
Future<List<MonthlyEvolution>> reportEvolution(Ref ref) async {
  final filter = ref.watch(reportFilterProvider);
  final (start, end) = filter.dateRange;
  final transactions = await ref.watch(reportTransactionsProvider.future);

  final startDay = filter.monthStartDay;
  return _evolution(
    transactions,
    FinancialPeriod.monthOf(start, startDay),
    FinancialPeriod.monthOf(end, startDay),
    startDay,
  );
}

/// Receitas e despesas de cada mês financeiro, de [first] a [last].
List<MonthlyEvolution> _evolution(
  List<Transaction> transactions,
  DateTime first,
  DateTime last,
  int startDay,
) {
  final result = <MonthlyEvolution>[];
  var cursor = first;

  while (!cursor.isAfter(last)) {
    final month = cursor;
    final inMonth = transactions
        .where((t) => FinancialPeriod.monthOf(t.date, startDay) == month);
    final income = sumCompleted(inMonth, TransactionType.income);
    final expense = sumCompleted(inMonth, TransactionType.expense);

    result.add(MonthlyEvolution(
      month: month,
      income: income,
      expense: expense,
      balance: income - expense,
    ));
    cursor = DateTime(cursor.year, cursor.month + 1);
  }

  return result;
}

/// Total de um relatório cujos lançamentos se quer ver.
final class ReportTarget extends Equatable {
  const ReportTarget({
    required this.categoryId,
    this.subcategoryId,
    required this.title,
    required this.start,
    required this.end,
    this.accountId,
    this.monthStartDay = 1,
  });

  /// De um item de [groupExpenses], no período e na conta de [filter].
  factory ReportTarget.of(CategoryExpense item, ReportFilterState filter) {
    final (start, end) = filter.dateRange;
    return ReportTarget(
      categoryId: item.categoryId,
      subcategoryId: item.subcategoryId ?? filter.subcategoryId,
      title: item.categoryName,
      start: start,
      end: end,
      accountId: filter.accountId,
      monthStartDay: filter.monthStartDay,
    );
  }

  /// Id da categoria ou [kNoCategory].
  final String categoryId;

  /// Id da subcategoria, [Subcategory.none], ou nulo para a categoria toda.
  final String? subcategoryId;
  final String title;
  final DateTime start;
  final DateTime end;
  final String? accountId;
  final int monthStartDay;

  bool matches(Transaction t, CategoryLookup lookup) {
    if (t.type != TransactionType.expense) return false;
    final bucket = expenseBucket(t, lookup);
    return bucket.categoryId == categoryId &&
        (subcategoryId == null || bucket.subcategoryId == subcategoryId);
  }

  @override
  List<Object?> get props => [
        categoryId,
        subcategoryId,
        title,
        start,
        end,
        accountId,
        monthStartDay,
      ];
}

/// Lançamentos de um [ReportTarget] e a evolução mensal dele.
final class ReportEntries {
  const ReportEntries({required this.transactions, required this.evolution});

  /// Do período, do mais recente para o mais antigo.
  final List<Transaction> transactions;

  /// Ao menos 6 meses, terminando no último mês do período.
  final List<MonthlyEvolution> evolution;

  int get total => sumCompleted(transactions, TransactionType.expense);
}

@riverpod
Stream<ReportEntries> reportEntries(Ref ref, ReportTarget target) {
  final lookup = ref.watch(categoryLookupProvider);
  final startDay = target.monthStartDay;
  final last = FinancialPeriod.monthOf(target.end, startDay);
  final sixMonths = DateTime(last.year, last.month - 5);
  final ofStart = FinancialPeriod.monthOf(target.start, startDay);
  final first = ofStart.isBefore(sixMonths) ? ofStart : sixMonths;

  return ref
      .watch(transactionRepositoryProvider)
      .watchTransactions(
        filter: TransactionFilter(
          startDate: FinancialPeriod.start(first, startDay),
          endDate: FinancialPeriod.end(last, startDay),
          accountId: target.accountId,
          status: TransactionStatus.completed,
          limit: null,
        ),
      )
      .map((all) {
    final matching = [
      for (final t in all)
        if (target.matches(t, lookup)) t,
    ];
    return ReportEntries(
      transactions: [
        for (final t in matching)
          if (!t.date.isBefore(target.start) && !t.date.isAfter(target.end)) t,
      ]..sort((a, b) => b.date.compareTo(a.date)),
      evolution: _evolution(matching, first, last, startDay),
    );
  });
}
