// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(budgetRemoteDataSource)
final budgetRemoteDataSourceProvider = BudgetRemoteDataSourceProvider._();

final class BudgetRemoteDataSourceProvider extends $FunctionalProvider<
    BudgetRemoteDataSource,
    BudgetRemoteDataSource,
    BudgetRemoteDataSource> with $Provider<BudgetRemoteDataSource> {
  BudgetRemoteDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'budgetRemoteDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$budgetRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<BudgetRemoteDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BudgetRemoteDataSource create(Ref ref) {
    return budgetRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetRemoteDataSource>(value),
    );
  }
}

String _$budgetRemoteDataSourceHash() =>
    r'ccd4321ff616510c9c2ef33583ce33b0596e1173';

@ProviderFor(budgetRepository)
final budgetRepositoryProvider = BudgetRepositoryProvider._();

final class BudgetRepositoryProvider extends $FunctionalProvider<
    BudgetRepository,
    BudgetRepository,
    BudgetRepository> with $Provider<BudgetRepository> {
  BudgetRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'budgetRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$budgetRepositoryHash();

  @$internal
  @override
  $ProviderElement<BudgetRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BudgetRepository create(Ref ref) {
    return budgetRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetRepository>(value),
    );
  }
}

String _$budgetRepositoryHash() => r'5d32855aa7cf54d055cc146df90a1b9c7c77ade3';

/// Stream de orçamentos ativos do usuário.

@ProviderFor(watchBudgets)
final watchBudgetsProvider = WatchBudgetsProvider._();

/// Stream de orçamentos ativos do usuário.

final class WatchBudgetsProvider extends $FunctionalProvider<
        AsyncValue<List<Budget>>, List<Budget>, Stream<List<Budget>>>
    with $FutureModifier<List<Budget>>, $StreamProvider<List<Budget>> {
  /// Stream de orçamentos ativos do usuário.
  WatchBudgetsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'watchBudgetsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchBudgetsHash();

  @$internal
  @override
  $StreamProviderElement<List<Budget>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Budget>> create(Ref ref) {
    return watchBudgets(ref);
  }
}

String _$watchBudgetsHash() => r'2bf7ff5245b9e4b3cb9f8c86946c1973f5de204c';

/// Lista de [BudgetProgress] calculada para o mês informado, atualizada a
/// cada lançamento.

@ProviderFor(budgetProgressList)
final budgetProgressListProvider = BudgetProgressListFamily._();

/// Lista de [BudgetProgress] calculada para o mês informado, atualizada a
/// cada lançamento.

final class BudgetProgressListProvider extends $FunctionalProvider<
        AsyncValue<List<BudgetProgress>>,
        List<BudgetProgress>,
        FutureOr<List<BudgetProgress>>>
    with
        $FutureModifier<List<BudgetProgress>>,
        $FutureProvider<List<BudgetProgress>> {
  /// Lista de [BudgetProgress] calculada para o mês informado, atualizada a
  /// cada lançamento.
  BudgetProgressListProvider._(
      {required BudgetProgressListFamily super.from,
      required DateTime super.argument})
      : super(
          retry: null,
          name: r'budgetProgressListProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$budgetProgressListHash();

  @override
  String toString() {
    return r'budgetProgressListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<BudgetProgress>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<BudgetProgress>> create(Ref ref) {
    final argument = this.argument as DateTime;
    return budgetProgressList(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetProgressListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$budgetProgressListHash() =>
    r'f13da857fcccfa167c1199cb2c447b693eaeeea4';

/// Lista de [BudgetProgress] calculada para o mês informado, atualizada a
/// cada lançamento.

final class BudgetProgressListFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<BudgetProgress>>, DateTime> {
  BudgetProgressListFamily._()
      : super(
          retry: null,
          name: r'budgetProgressListProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Lista de [BudgetProgress] calculada para o mês informado, atualizada a
  /// cada lançamento.

  BudgetProgressListProvider call(
    DateTime month,
  ) =>
      BudgetProgressListProvider._(argument: month, from: this);

  @override
  String toString() => r'budgetProgressListProvider';
}

/// Notifier responsável por criar, editar e remover orçamentos.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(BudgetNotifier)
final budgetProvider = BudgetNotifierProvider._();

/// Notifier responsável por criar, editar e remover orçamentos.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class BudgetNotifierProvider
    extends $NotifierProvider<BudgetNotifier, AsyncValue<void>> {
  /// Notifier responsável por criar, editar e remover orçamentos.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  BudgetNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'budgetProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$budgetNotifierHash();

  @$internal
  @override
  BudgetNotifier create() => BudgetNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$budgetNotifierHash() => r'a871bc0942a2b3d0e1244154e66ea0dcc7d03754';

/// Notifier responsável por criar, editar e remover orçamentos.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

abstract class _$BudgetNotifier extends $Notifier<AsyncValue<void>> {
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
