// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(transactionRemoteDataSource)
final transactionRemoteDataSourceProvider =
    TransactionRemoteDataSourceProvider._();

final class TransactionRemoteDataSourceProvider extends $FunctionalProvider<
    TransactionRemoteDataSource,
    TransactionRemoteDataSource,
    TransactionRemoteDataSource> with $Provider<TransactionRemoteDataSource> {
  TransactionRemoteDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transactionRemoteDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<TransactionRemoteDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransactionRemoteDataSource create(Ref ref) {
    return transactionRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionRemoteDataSource>(value),
    );
  }
}

String _$transactionRemoteDataSourceHash() =>
    r'f5a424dcabfa2d76422424784f9d6bf0e046963e';

@ProviderFor(transactionRepository)
final transactionRepositoryProvider = TransactionRepositoryProvider._();

final class TransactionRepositoryProvider extends $FunctionalProvider<
    TransactionRepository,
    TransactionRepository,
    TransactionRepository> with $Provider<TransactionRepository> {
  TransactionRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transactionRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionRepositoryHash();

  @$internal
  @override
  $ProviderElement<TransactionRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransactionRepository create(Ref ref) {
    return transactionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionRepository>(value),
    );
  }
}

String _$transactionRepositoryHash() =>
    r'0d6a466eb1547ea5f715ba214719fa13314a0db8';

/// Últimas 10 transações do usuário, ordenadas por data desc.

@ProviderFor(watchRecentTransactions)
final watchRecentTransactionsProvider = WatchRecentTransactionsProvider._();

/// Últimas 10 transações do usuário, ordenadas por data desc.

final class WatchRecentTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Últimas 10 transações do usuário, ordenadas por data desc.
  WatchRecentTransactionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'watchRecentTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchRecentTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    return watchRecentTransactions(ref);
  }
}

String _$watchRecentTransactionsHash() =>
    r'b00f27792f7f7ee4386b967df5d4f211bd219385';

/// Total de receitas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

@ProviderFor(monthlyIncome)
final monthlyIncomeProvider = MonthlyIncomeFamily._();

/// Total de receitas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

final class MonthlyIncomeProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Total de receitas em um determinado mês.
  /// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).
  MonthlyIncomeProvider._(
      {required MonthlyIncomeFamily super.from,
      required DateTime super.argument})
      : super(
          retry: null,
          name: r'monthlyIncomeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$monthlyIncomeHash();

  @override
  String toString() {
    return r'monthlyIncomeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    final argument = this.argument as DateTime;
    return monthlyIncome(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyIncomeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyIncomeHash() => r'831713e557306f95303838d9cfad4bda42eaf6bb';

/// Total de receitas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

final class MonthlyIncomeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int>, DateTime> {
  MonthlyIncomeFamily._()
      : super(
          retry: null,
          name: r'monthlyIncomeProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Total de receitas em um determinado mês.
  /// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

  MonthlyIncomeProvider call(
    DateTime month,
  ) =>
      MonthlyIncomeProvider._(argument: month, from: this);

  @override
  String toString() => r'monthlyIncomeProvider';
}

/// Total de despesas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

@ProviderFor(monthlyExpense)
final monthlyExpenseProvider = MonthlyExpenseFamily._();

/// Total de despesas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

final class MonthlyExpenseProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Total de despesas em um determinado mês.
  /// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).
  MonthlyExpenseProvider._(
      {required MonthlyExpenseFamily super.from,
      required DateTime super.argument})
      : super(
          retry: null,
          name: r'monthlyExpenseProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$monthlyExpenseHash();

  @override
  String toString() {
    return r'monthlyExpenseProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    final argument = this.argument as DateTime;
    return monthlyExpense(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyExpenseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyExpenseHash() => r'b1ac56fdfdbb187a918ca3ede76926ec0301094c';

/// Total de despesas em um determinado mês.
/// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

final class MonthlyExpenseFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int>, DateTime> {
  MonthlyExpenseFamily._()
      : super(
          retry: null,
          name: r'monthlyExpenseProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Total de despesas em um determinado mês.
  /// [month] deve ser o primeiro dia do mês (ex: DateTime(2025, 4)).

  MonthlyExpenseProvider call(
    DateTime month,
  ) =>
      MonthlyExpenseProvider._(argument: month, from: this);

  @override
  String toString() => r'monthlyExpenseProvider';
}

/// Retorna o resumo dos últimos 6 meses para exibição em gráfico.

@ProviderFor(monthlySummaryList)
final monthlySummaryListProvider = MonthlySummaryListProvider._();

/// Retorna o resumo dos últimos 6 meses para exibição em gráfico.

final class MonthlySummaryListProvider extends $FunctionalProvider<
        AsyncValue<List<MonthlySummary>>,
        List<MonthlySummary>,
        FutureOr<List<MonthlySummary>>>
    with
        $FutureModifier<List<MonthlySummary>>,
        $FutureProvider<List<MonthlySummary>> {
  /// Retorna o resumo dos últimos 6 meses para exibição em gráfico.
  MonthlySummaryListProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'monthlySummaryListProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$monthlySummaryListHash();

  @$internal
  @override
  $FutureProviderElement<List<MonthlySummary>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<MonthlySummary>> create(Ref ref) {
    return monthlySummaryList(ref);
  }
}

String _$monthlySummaryListHash() =>
    r'c1f8d8264c513bdeb40b05c8dd9983348db8f279';

/// Notifier do estado de filtros da tela de transações.

@ProviderFor(TransactionFilterNotifier)
final transactionFilterProvider = TransactionFilterNotifierProvider._();

/// Notifier do estado de filtros da tela de transações.
final class TransactionFilterNotifierProvider extends $NotifierProvider<
    TransactionFilterNotifier, TransactionFilterState> {
  /// Notifier do estado de filtros da tela de transações.
  TransactionFilterNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transactionFilterProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionFilterNotifierHash();

  @$internal
  @override
  TransactionFilterNotifier create() => TransactionFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionFilterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionFilterState>(value),
    );
  }
}

String _$transactionFilterNotifierHash() =>
    r'08191aa0d7fee06e3f6f7147e99713c34fa19b3b';

/// Notifier do estado de filtros da tela de transações.

abstract class _$TransactionFilterNotifier
    extends $Notifier<TransactionFilterState> {
  TransactionFilterState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<TransactionFilterState, TransactionFilterState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<TransactionFilterState, TransactionFilterState>,
        TransactionFilterState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Stream de transações com filtros dinâmicos aplicados.

@ProviderFor(watchFilteredTransactions)
final watchFilteredTransactionsProvider = WatchFilteredTransactionsProvider._();

/// Stream de transações com filtros dinâmicos aplicados.

final class WatchFilteredTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Stream de transações com filtros dinâmicos aplicados.
  WatchFilteredTransactionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'watchFilteredTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchFilteredTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    return watchFilteredTransactions(ref);
  }
}

String _$watchFilteredTransactionsHash() =>
    r'7d57feb534ec72a052f5c1ff416be7f3f107e641';

/// Notifier para operações de criação, edição e exclusão de transações.
///
/// Estado: [AsyncValue<void>] — AsyncData = idle/success, AsyncLoading = em progresso,
/// AsyncError = falha com mensagem.

@ProviderFor(TransactionNotifier)
final transactionProvider = TransactionNotifierProvider._();

/// Notifier para operações de criação, edição e exclusão de transações.
///
/// Estado: [AsyncValue<void>] — AsyncData = idle/success, AsyncLoading = em progresso,
/// AsyncError = falha com mensagem.
final class TransactionNotifierProvider
    extends $NotifierProvider<TransactionNotifier, AsyncValue<void>> {
  /// Notifier para operações de criação, edição e exclusão de transações.
  ///
  /// Estado: [AsyncValue<void>] — AsyncData = idle/success, AsyncLoading = em progresso,
  /// AsyncError = falha com mensagem.
  TransactionNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transactionProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionNotifierHash();

  @$internal
  @override
  TransactionNotifier create() => TransactionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$transactionNotifierHash() =>
    r'b1fe50b1be98d6b0032ac08510686e1abc443934';

/// Notifier para operações de criação, edição e exclusão de transações.
///
/// Estado: [AsyncValue<void>] — AsyncData = idle/success, AsyncLoading = em progresso,
/// AsyncError = falha com mensagem.

abstract class _$TransactionNotifier extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
        AsyncValue<void>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Carrega uma transação específica por ID (para tela de detalhe).

@ProviderFor(transactionById)
final transactionByIdProvider = TransactionByIdFamily._();

/// Carrega uma transação específica por ID (para tela de detalhe).

final class TransactionByIdProvider extends $FunctionalProvider<
        AsyncValue<Transaction?>, Transaction?, FutureOr<Transaction?>>
    with $FutureModifier<Transaction?>, $FutureProvider<Transaction?> {
  /// Carrega uma transação específica por ID (para tela de detalhe).
  TransactionByIdProvider._(
      {required TransactionByIdFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'transactionByIdProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transactionByIdHash();

  @override
  String toString() {
    return r'transactionByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Transaction?> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Transaction?> create(Ref ref) {
    final argument = this.argument as String;
    return transactionById(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionByIdHash() => r'b9bffbca49f9cb950eee5050833f0d6eb8316861';

/// Carrega uma transação específica por ID (para tela de detalhe).

final class TransactionByIdFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Transaction?>, String> {
  TransactionByIdFamily._()
      : super(
          retry: null,
          name: r'transactionByIdProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Carrega uma transação específica por ID (para tela de detalhe).

  TransactionByIdProvider call(
    String id,
  ) =>
      TransactionByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'transactionByIdProvider';
}

/// Stream das últimas 30 transações de uma conta específica.
///
/// Usado na tela de detalhe da conta para exibir o extrato.

@ProviderFor(watchAccountTransactions)
final watchAccountTransactionsProvider = WatchAccountTransactionsFamily._();

/// Stream das últimas 30 transações de uma conta específica.
///
/// Usado na tela de detalhe da conta para exibir o extrato.

final class WatchAccountTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Stream das últimas 30 transações de uma conta específica.
  ///
  /// Usado na tela de detalhe da conta para exibir o extrato.
  WatchAccountTransactionsProvider._(
      {required WatchAccountTransactionsFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'watchAccountTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchAccountTransactionsHash();

  @override
  String toString() {
    return r'watchAccountTransactionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    final argument = this.argument as String;
    return watchAccountTransactions(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WatchAccountTransactionsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchAccountTransactionsHash() =>
    r'605f4b9bf27927f86d57b57b22f894945036bec3';

/// Stream das últimas 30 transações de uma conta específica.
///
/// Usado na tela de detalhe da conta para exibir o extrato.

final class WatchAccountTransactionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Transaction>>, String> {
  WatchAccountTransactionsFamily._()
      : super(
          retry: null,
          name: r'watchAccountTransactionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Stream das últimas 30 transações de uma conta específica.
  ///
  /// Usado na tela de detalhe da conta para exibir o extrato.

  WatchAccountTransactionsProvider call(
    String accountId,
  ) =>
      WatchAccountTransactionsProvider._(argument: accountId, from: this);

  @override
  String toString() => r'watchAccountTransactionsProvider';
}

/// Stream das transações de um cartão de crédito para um período de fatura.
///
/// [yearMonth] no formato 'YYYY-MM'. Filtra um intervalo amplo que cobre o
/// ciclo de cobrança típico (mês anterior + mês atual).

@ProviderFor(watchCreditCardTransactions)
final watchCreditCardTransactionsProvider =
    WatchCreditCardTransactionsFamily._();

/// Stream das transações de um cartão de crédito para um período de fatura.
///
/// [yearMonth] no formato 'YYYY-MM'. Filtra um intervalo amplo que cobre o
/// ciclo de cobrança típico (mês anterior + mês atual).

final class WatchCreditCardTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Stream das transações de um cartão de crédito para um período de fatura.
  ///
  /// [yearMonth] no formato 'YYYY-MM'. Filtra um intervalo amplo que cobre o
  /// ciclo de cobrança típico (mês anterior + mês atual).
  WatchCreditCardTransactionsProvider._(
      {required WatchCreditCardTransactionsFamily super.from,
      required (
        String,
        String,
      )
          super.argument})
      : super(
          retry: null,
          name: r'watchCreditCardTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchCreditCardTransactionsHash();

  @override
  String toString() {
    return r'watchCreditCardTransactionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    final argument = this.argument as (
      String,
      String,
    );
    return watchCreditCardTransactions(
      ref,
      argument.$1,
      argument.$2,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WatchCreditCardTransactionsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchCreditCardTransactionsHash() =>
    r'ced19204c8962a6286d1b2cb7d6c5aa3aa782b9e';

/// Stream das transações de um cartão de crédito para um período de fatura.
///
/// [yearMonth] no formato 'YYYY-MM'. Filtra um intervalo amplo que cobre o
/// ciclo de cobrança típico (mês anterior + mês atual).

final class WatchCreditCardTransactionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
            Stream<List<Transaction>>,
            (
              String,
              String,
            )> {
  WatchCreditCardTransactionsFamily._()
      : super(
          retry: null,
          name: r'watchCreditCardTransactionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Stream das transações de um cartão de crédito para um período de fatura.
  ///
  /// [yearMonth] no formato 'YYYY-MM'. Filtra um intervalo amplo que cobre o
  /// ciclo de cobrança típico (mês anterior + mês atual).

  WatchCreditCardTransactionsProvider call(
    String cardId,
    String yearMonth,
  ) =>
      WatchCreditCardTransactionsProvider._(argument: (
        cardId,
        yearMonth,
      ), from: this);

  @override
  String toString() => r'watchCreditCardTransactionsProvider';
}
