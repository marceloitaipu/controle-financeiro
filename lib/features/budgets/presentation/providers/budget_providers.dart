// lib/features/budgets/presentation/providers/budget_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/firebase_providers.dart';
import '../../data/datasources/budget_remote_datasource.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';

part 'budget_providers.g.dart';

// ── Infra ──────────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
BudgetRemoteDataSource budgetRemoteDataSource(Ref ref) {
  return BudgetRemoteDataSourceImpl(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
}

@Riverpod(keepAlive: true)
BudgetRepository budgetRepository(Ref ref) {
  return BudgetRepositoryImpl(
    ref.watch(budgetRemoteDataSourceProvider),
    ref.watch(currentUserIdProvider),
  );
}

// ── Streams ────────────────────────────────────────────────────────────────

/// Stream de orçamentos ativos do usuário.
@riverpod
Stream<List<Budget>> watchBudgets(Ref ref) {
  return ref.watch(budgetRepositoryProvider).watchBudgets();
}

// ── Modelo de progresso ────────────────────────────────────────────────────

/// Progresso calculado de um orçamento para um período específico.
final class BudgetProgress {
  const BudgetProgress({
    required this.budget,
    required this.spentAmount,
  });

  final Budget budget;

  /// Total gasto no período (centavos).
  final int spentAmount;

  /// Percentual gasto (0.0 – N). Pode ultrapassar 1.0 se estourado.
  double get percentage =>
      budget.amount == 0 ? 0 : spentAmount / budget.amount;

  /// Quanto ainda resta do orçamento (pode ser negativo se estourado).
  int get remaining => budget.amount - spentAmount;

  /// O gasto atingiu ou ultrapassou o limiar de alerta.
  bool get isAlert => percentage >= budget.alertThreshold;

  /// O gasto chegou a 100% do orçamento.
  bool get isLimitReached => budget.amount > 0 && spentAmount >= budget.amount;

  /// O orçamento foi estourado.
  bool get isOverBudget => spentAmount > budget.amount;
}

/// Retorna a data de início e fim para um orçamento no mês de referência.
///
/// Orçamentos mensais e anuais seguem o período financeiro que começa no dia
/// [startDay] (ver [FinancialPeriod]).
(DateTime start, DateTime end) budgetDateRange(
  Budget budget,
  DateTime month, {
  int startDay = 1,
}) {
  return switch (budget.period) {
    BudgetPeriod.monthly => FinancialPeriod.range(month, startDay),
    BudgetPeriod.yearly => (
        FinancialPeriod.start(DateTime(month.year, 1), startDay),
        FinancialPeriod.end(DateTime(month.year, 12), startDay),
      ),
    BudgetPeriod.weekly => () {
        // Início da semana atual (segunda-feira ISO)
        final weekday = month.weekday; // 1=Seg … 7=Dom
        final start = DateTime(
          month.year,
          month.month,
          month.day - (weekday - 1),
        );
        final end = start
            .add(const Duration(days: 7))
            .subtract(const Duration(seconds: 1));
        return (start, end);
      }(),
    BudgetPeriod.custom => (
        budget.startDate,
        budget.endDate ??
            DateTime(month.year, month.month + 1, 1)
                .subtract(const Duration(seconds: 1)),
      ),
  };
}

/// Total gasto na categoria ou subcategoria do orçamento, em centavos, sem
/// contar os cancelados.
int budgetSpent(Budget budget, Iterable<Transaction> transactions) =>
    transactions
        .where((t) =>
            t.categoryId == budget.categoryId &&
            (budget.subcategoryId == null ||
                t.subcategoryId == budget.subcategoryId) &&
            t.type == TransactionType.expense &&
            t.status != TransactionStatus.cancelled)
        .fold(0, (total, t) => total + t.amount);

/// Total orçado e gasto, em centavos.
///
/// O orçamento de uma subcategoria já faz parte do da categoria dela: só
/// entra na soma quando a categoria não tem orçamento próprio.
({int budgeted, int spent}) budgetTotals(List<BudgetProgress> items) {
  final whole = {
    for (final p in items)
      if (p.budget.subcategoryId == null) p.budget.categoryId,
  };
  var budgeted = 0, spent = 0;
  for (final p in items) {
    if (p.budget.subcategoryId != null && whole.contains(p.budget.categoryId)) {
      continue;
    }
    budgeted += p.budget.amount;
    spent += p.spentAmount;
  }
  return (budgeted: budgeted, spent: spent);
}

/// Soma dos orçamentos das subcategorias de [parent], do mesmo período.
int subcategoryBudgetsTotal(BudgetProgress parent, List<BudgetProgress> items) {
  if (parent.budget.subcategoryId != null) return 0;
  return items
      .where((p) =>
          p.budget.subcategoryId != null &&
          p.budget.categoryId == parent.budget.categoryId &&
          p.budget.period == parent.budget.period)
      .fold(0, (total, p) => total + p.budget.amount);
}

/// Lista de [BudgetProgress] calculada para o mês informado, atualizada a
/// cada lançamento.
@riverpod
Future<List<BudgetProgress>> budgetProgressList(
  Ref ref,
  DateTime month,
) async {
  final startDay = ref.watch(monthStartDayProvider);
  // Aguarda a lista de orçamentos ativos.
  final budgets = await ref.watch(watchBudgetsProvider.future);

  // No período atual, a semana do orçamento semanal é a de hoje.
  final isCurrent = month == FinancialPeriod.current(startDay);
  final results = <BudgetProgress>[];

  for (final budget in budgets) {
    final reference = isCurrent && budget.period == BudgetPeriod.weekly
        ? DateTime.now()
        : month;
    final (start, end) = budgetDateRange(budget, reference, startDay: startDay);
    final transactions =
        await ref.watch(transactionsBetweenProvider(start, end).future);
    results.add(BudgetProgress(
      budget: budget,
      spentAmount: budgetSpent(budget, transactions),
    ));
  }

  // Ordena: estourados primeiro, depois por percentual decrescente.
  results.sort((a, b) => b.percentage.compareTo(a.percentage));
  return results;
}

// ── CRUD ───────────────────────────────────────────────────────────────────

/// Notifier responsável por criar, editar e remover orçamentos.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
@Riverpod(keepAlive: true)
class BudgetNotifier extends _$BudgetNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> createBudget(Budget budget) async {
    state = const AsyncLoading();
    final result =
        await ref.read(budgetRepositoryProvider).createBudget(budget);
    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }

  Future<bool> updateBudget(Budget budget) async {
    state = const AsyncLoading();
    final result =
        await ref.read(budgetRepositoryProvider).updateBudget(budget);
    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }

  Future<bool> deleteBudget(String id) async {
    state = const AsyncLoading();
    final result =
        await ref.read(budgetRepositoryProvider).deleteBudget(id);
    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }
}
