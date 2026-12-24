// lib/features/reports/presentation/providers/report_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../categories/domain/entities/category.dart';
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
}

// ── Estado dos filtros do relatório ───────────────────────────────────────

final class ReportFilterState {
  const ReportFilterState({
    this.period = ReportPeriod.thisMonth,
    this.customStart,
    this.customEnd,
    this.categoryId,
    this.accountId,
    this.monthStartDay = 1,
  });

  final ReportPeriod period;

  /// Dia de início do período financeiro (ver [FinancialPeriod]).
  final int monthStartDay;
  final DateTime? customStart;
  final DateTime? customEnd;
  final String? categoryId;
  final String? accountId;

  (DateTime start, DateTime end) get dateRange =>
      period.dateRange(customStart, customEnd, startDay: monthStartDay);

  ReportFilterState copyWith({
    ReportPeriod? period,
    DateTime? customStart,
    DateTime? customEnd,
    String? categoryId,
    String? accountId,
    bool clearCategory = false,
    bool clearAccount = false,
  }) =>
      ReportFilterState(
        period: period ?? this.period,
        customStart: customStart ?? this.customStart,
        customEnd: customEnd ?? this.customEnd,
        categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
        accountId: clearAccount ? null : (accountId ?? this.accountId),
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

  void setCategoryId(String? id) =>
      state = id == null ? state.copyWith(clearCategory: true) : state.copyWith(categoryId: id);

  void setAccountId(String? id) =>
      state = id == null ? state.copyWith(clearAccount: true) : state.copyWith(accountId: id);

  void reset() => state =
      ReportFilterState(monthStartDay: ref.read(monthStartDayProvider));
}

// ── Modelos de dados ──────────────────────────────────────────────────────

final class CategoryExpense {
  const CategoryExpense({
    required this.categoryId,
    required this.categoryName,
    required this.colorHex,
    required this.iconCodePoint,
    required this.iconFontFamily,
    required this.total,
    required this.percentage,
    required this.transactionCount,
  });

  final String categoryId;
  final String categoryName;
  final String colorHex;
  final int iconCodePoint;
  final String iconFontFamily;
  final int total; // centavos
  final double percentage;
  final int transactionCount;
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
  final (start, end) = filter.dateRange;

  return ref.watch(transactionRepositoryProvider).watchTransactions(
        filter: TransactionFilter(
          startDate: start,
          endDate: end,
          categoryId: filter.categoryId,
          accountId: filter.accountId,
          status: TransactionStatus.completed,
          limit: null,
        ),
      );
}

/// Resumo consolidado do período.
@riverpod
Future<ReportSummary> reportSummary(Ref ref) async {
  final txAsync = await ref.watch(reportTransactionsProvider.future);
  final filter = ref.watch(reportFilterProvider);
  final (start, end) = filter.dateRange;
  final days = end.difference(start).inDays + 1;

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
    avgExpensePerDay: days > 0 ? expense ~/ days : 0,
    biggestExpense: biggest,
  );
}

/// Despesas agrupadas por categoria com percentual.
@riverpod
Future<List<CategoryExpense>> reportByCategory(Ref ref) async {
  final transactions =
      await ref.watch(reportTransactionsProvider.future);
  final categoriesAsync =
      ref.watch(watchCategoriesProvider(CategoryType.expense));

  final categories = categoriesAsync.maybeWhen(
    data: (list) => list,
    orElse: () => <Category>[],
  );

  final expenses = transactions
      .where((t) => t.type == TransactionType.expense);

  final Map<String, int> totals = {};
  final Map<String, int> counts = {};
  for (final t in expenses) {
    final key = t.categoryId ?? '_sem_categoria';
    totals[key] = (totals[key] ?? 0) + t.amount;
    counts[key] = (counts[key] ?? 0) + 1;
  }

  if (totals.isEmpty) return [];

  final grandTotal = totals.values.fold(0, (s, v) => s + v);

  final result = <CategoryExpense>[];
  for (final entry in totals.entries) {
    final cat = categories.cast<Category?>().firstWhere(
          (c) => c?.id == entry.key,
          orElse: () => null,
        );
    result.add(CategoryExpense(
      categoryId: entry.key,
      categoryName: cat?.name ?? 'Sem categoria',
      colorHex: cat?.colorHex ?? '#78909C',
      iconCodePoint: cat?.iconCodePoint ?? IconRegistry.fallback.codePoint,
      iconFontFamily: cat?.iconFontFamily ?? 'MaterialIcons',
      total: entry.value,
      percentage: grandTotal > 0 ? entry.value / grandTotal : 0,
      transactionCount: counts[entry.key] ?? 0,
    ));
  }

  result.sort((a, b) => b.total.compareTo(a.total));
  return result;
}

/// Evolução mensal no período selecionado (mês a mês).
@riverpod
Future<List<MonthlyEvolution>> reportEvolution(Ref ref) async {
  final filter = ref.watch(reportFilterProvider);
  final (start, end) = filter.dateRange;
  final transactions = await ref.watch(reportTransactionsProvider.future);

  final List<MonthlyEvolution> result = [];
  final startDay = filter.monthStartDay;
  var cursor = FinancialPeriod.monthOf(start, startDay);
  final last = FinancialPeriod.monthOf(end, startDay);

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
