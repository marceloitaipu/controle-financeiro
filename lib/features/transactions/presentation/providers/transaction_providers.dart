// lib/features/transactions/presentation/providers/transaction_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/firebase_providers.dart';
import '../../../categories/domain/entities/subcategory.dart';
import '../../data/datasources/transaction_remote_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/month_start_day_provider.dart';

part 'transaction_providers.g.dart';

// ── Infra (keepAlive) ─────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
TransactionRemoteDataSource transactionRemoteDataSource(Ref ref) {
  return TransactionRemoteDataSourceImpl(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
}

@Riverpod(keepAlive: true)
TransactionRepository transactionRepository(Ref ref) {
  return TransactionRepositoryImpl(
    ref.watch(transactionRemoteDataSourceProvider),
    ref.watch(currentUserIdProvider),
  );
}

// ── Streams ───────────────────────────────────────────────────────────────────

/// Últimas 10 transações do usuário, ordenadas por data desc.
@riverpod
Stream<List<Transaction>> watchRecentTransactions(Ref ref) {
  return ref.watch(transactionRepositoryProvider).watchTransactions(
        filter: const TransactionFilter(limit: 10),
      );
}

/// Todas as transações com data entre [start] e [end], em tempo real.
@riverpod
Stream<List<Transaction>> transactionsBetween(
  Ref ref,
  DateTime start,
  DateTime end,
) {
  return ref.watch(transactionRepositoryProvider).watchTransactions(
        filter: TransactionFilter(startDate: start, endDate: end, limit: null),
      );
}

// ── Totais mensais ────────────────────────────────────────────────────────────

/// Soma das transações concluídas de [type].
int sumCompleted(Iterable<Transaction> transactions, TransactionType type) =>
    transactions
        .where((t) =>
            t.type == type && t.status == TransactionStatus.completed)
        .fold(0, (total, t) => total + t.amount);

/// Total de receitas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).
@riverpod
AsyncValue<int> monthlyIncome(Ref ref, DateTime month) =>
    _monthlyTotal(ref, month, TransactionType.income);

/// Total de despesas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).
@riverpod
AsyncValue<int> monthlyExpense(Ref ref, DateTime month) =>
    _monthlyTotal(ref, month, TransactionType.expense);

AsyncValue<int> _monthlyTotal(Ref ref, DateTime month, TransactionType type) {
  final (start, end) =
      FinancialPeriod.range(month, ref.watch(monthStartDayProvider));
  return ref
      .watch(transactionsBetweenProvider(start, end))
      .whenData((list) => sumCompleted(list, type));
}

// ── Resumo dos últimos 6 meses (para gráfico) ─────────────────────────────────

/// Resumo mensal de receitas e despesas para um único mês.
final class MonthlySummary {
  const MonthlySummary({
    required this.month,
    required this.income,
    required this.expense,
  });

  final DateTime month;

  /// Receitas do mês em centavos.
  final int income;

  /// Despesas do mês em centavos.
  final int expense;

  /// Resultado do mês (receitas − despesas) em centavos.
  int get result => income - expense;
}

/// Retorna o resumo dos últimos 6 meses para exibição em gráfico.
@riverpod
Future<List<MonthlySummary>> monthlySummaryList(Ref ref) async {
  final startDay = ref.watch(monthStartDayProvider);
  final current = FinancialPeriod.current(startDay);
  final months = [
    for (var i = 5; i >= 0; i--) DateTime(current.year, current.month - i),
  ];
  final transactions = await ref.watch(transactionsBetweenProvider(
    FinancialPeriod.start(months.first, startDay),
    FinancialPeriod.end(months.last, startDay),
  ).future);

  return [
    for (final month in months)
      () {
        final inMonth = transactions.where(
            (t) => FinancialPeriod.monthOf(t.date, startDay) == month);
        return MonthlySummary(
          month: month,
          income: sumCompleted(inMonth, TransactionType.income),
          expense: sumCompleted(inMonth, TransactionType.expense),
        );
      }(),
  ];
}

// ── Filtro de transações ──────────────────────────────────────────────────────

/// Estado imutável dos filtros da tela de transações.
final class TransactionFilterState {
  const TransactionFilterState({
    this.type,
    this.startDate,
    this.endDate,
    this.accountId,
    this.categoryId,
    this.subcategoryId,
    this.limit = pageSize,
  });

  /// Quantos lançamentos a lista traz de cada vez.
  static const int pageSize = 100;

  /// Quantos lançamentos, dos mais recentes, a lista traz. Volta a
  /// [pageSize] quando um filtro muda.
  final int limit;

  final TransactionType? type;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? accountId;
  final String? categoryId;

  /// Subcategoria de [categoryId], ou [Subcategory.none].
  final String? subcategoryId;

  bool get hasActiveFilters =>
      type != null ||
      startDate != null ||
      endDate != null ||
      accountId != null ||
      categoryId != null;

  int get activeFilterCount => [
        type,
        startDate ?? endDate,
        accountId,
        categoryId,
        subcategoryId,
      ].where((e) => e != null).length;

  TransactionFilter toFilter() => TransactionFilter(
        type: type,
        startDate: startDate,
        endDate: endDate,
        accountId: accountId,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        limit: limit,
      );

  /// Os mesmos filtros, trazendo mais [pageSize] lançamentos antigos.
  TransactionFilterState withMore() => TransactionFilterState(
        type: type,
        startDate: startDate,
        endDate: endDate,
        accountId: accountId,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        limit: limit + pageSize,
      );

  TransactionFilterState withType(TransactionType? t) => TransactionFilterState(
        type: t,
        startDate: startDate,
        endDate: endDate,
        accountId: accountId,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
      );

  TransactionFilterState withDateRange(DateTime? start, DateTime? end) =>
      TransactionFilterState(
        type: type,
        startDate: start,
        endDate: end,
        accountId: accountId,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
      );

  TransactionFilterState withAccount(String? id) => TransactionFilterState(
        type: type,
        startDate: startDate,
        endDate: endDate,
        accountId: id,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
      );

  TransactionFilterState withCategory(String? id) => TransactionFilterState(
        type: type,
        startDate: startDate,
        endDate: endDate,
        accountId: accountId,
        // A subcategoria é da categoria anterior: sai junto.
        categoryId: id,
      );

  TransactionFilterState withSubcategory(String? id) => TransactionFilterState(
        type: type,
        startDate: startDate,
        endDate: endDate,
        accountId: accountId,
        categoryId: categoryId,
        subcategoryId: id,
      );
}

/// Notifier do estado de filtros da tela de transações.
@riverpod
class TransactionFilterNotifier extends _$TransactionFilterNotifier {
  @override
  TransactionFilterState build() => const TransactionFilterState();

  void setType(TransactionType? type) => state = state.withType(type);
  void setDateRange(DateTime? start, DateTime? end) =>
      state = state.withDateRange(start, end);
  void setAccount(String? accountId) => state = state.withAccount(accountId);
  void setCategory(String? categoryId) =>
      state = state.withCategory(categoryId);
  void setSubcategory(String? subcategoryId) =>
      state = state.withSubcategory(subcategoryId);
  void showMore() => state = state.withMore();
  void reset() => state = const TransactionFilterState();
}

/// Stream de transações com filtros dinâmicos aplicados.
@riverpod
Stream<List<Transaction>> watchFilteredTransactions(Ref ref) {
  final filterState = ref.watch(transactionFilterProvider);
  return ref
      .watch(transactionRepositoryProvider)
      .watchTransactions(filter: filterState.toFilter());
}

// ── CRUD de transações ────────────────────────────────────────────────────────

/// Notifier para operações de criação, edição e exclusão de transações.
///
/// Estado: [AsyncValue<void>] — AsyncData = idle/success, AsyncLoading = em progresso,
/// AsyncError = falha com mensagem.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
@Riverpod(keepAlive: true)
class TransactionNotifier extends _$TransactionNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> createTransaction(Transaction transaction) async {
    state = const AsyncLoading();
    final result = await ref
        .read(transactionRepositoryProvider)
        .createTransaction(transaction);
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

  Future<bool> updateTransaction(
    Transaction transaction,
    Transaction oldTransaction,
  ) async {
    state = const AsyncLoading();
    final result = await ref
        .read(transactionRepositoryProvider)
        .updateTransaction(transaction, oldTransaction);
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

  Future<bool> deleteTransaction(Transaction transaction) async {
    state = const AsyncLoading();
    final result = await ref
        .read(transactionRepositoryProvider)
        .deleteTransaction(transaction);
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

// ── Transação por ID ──────────────────────────────────────────────────────────

/// Transação [id] em tempo real (null quando não existe).
@riverpod
Stream<Transaction?> transactionById(Ref ref, String id) =>
    ref.watch(transactionRepositoryProvider).watchTransaction(id);

// ── Transações por conta ──────────────────────────────────────────────────────

/// Todas as transações de uma conta, inclusive transferências recebidas.
///
/// Usado na tela de detalhe da conta: extrato e origem do saldo.
@riverpod
Stream<List<Transaction>> watchAccountTransactions(
  Ref ref,
  String accountId,
) {
  return ref.watch(transactionRepositoryProvider).watchTransactions(
        filter: TransactionFilter(accountId: accountId, limit: null),
      );
}
