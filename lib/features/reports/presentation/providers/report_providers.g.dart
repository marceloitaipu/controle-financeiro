// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ReportFilter)
final reportFilterProvider = ReportFilterProvider._();

final class ReportFilterProvider
    extends $NotifierProvider<ReportFilter, ReportFilterState> {
  ReportFilterProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportFilterProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportFilterHash();

  @$internal
  @override
  ReportFilter create() => ReportFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportFilterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportFilterState>(value),
    );
  }
}

String _$reportFilterHash() => r'fad0d0fe2e5c4df5eddacf38a8d8a44ce68a270a';

abstract class _$ReportFilter extends $Notifier<ReportFilterState> {
  ReportFilterState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReportFilterState, ReportFilterState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<ReportFilterState, ReportFilterState>,
        ReportFilterState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Transações no período com filtros aplicados.

@ProviderFor(reportTransactions)
final reportTransactionsProvider = ReportTransactionsProvider._();

/// Transações no período com filtros aplicados.

final class ReportTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Transações no período com filtros aplicados.
  ReportTransactionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    return reportTransactions(ref);
  }
}

String _$reportTransactionsHash() =>
    r'adabe7623c92c4a88cc47731f9f02be4ce18d1f2';

/// Resumo consolidado do período.

@ProviderFor(reportSummary)
final reportSummaryProvider = ReportSummaryProvider._();

/// Resumo consolidado do período.

final class ReportSummaryProvider extends $FunctionalProvider<
        AsyncValue<ReportSummary>, ReportSummary, FutureOr<ReportSummary>>
    with $FutureModifier<ReportSummary>, $FutureProvider<ReportSummary> {
  /// Resumo consolidado do período.
  ReportSummaryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportSummaryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportSummaryHash();

  @$internal
  @override
  $FutureProviderElement<ReportSummary> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<ReportSummary> create(Ref ref) {
    return reportSummary(ref);
  }
}

String _$reportSummaryHash() => r'cf78cc5dc0099042866336f6c3d9fd817e3877d2';

/// Despesas agrupadas por categoria com percentual.

@ProviderFor(reportByCategory)
final reportByCategoryProvider = ReportByCategoryProvider._();

/// Despesas agrupadas por categoria com percentual.

final class ReportByCategoryProvider extends $FunctionalProvider<
        AsyncValue<List<CategoryExpense>>,
        List<CategoryExpense>,
        FutureOr<List<CategoryExpense>>>
    with
        $FutureModifier<List<CategoryExpense>>,
        $FutureProvider<List<CategoryExpense>> {
  /// Despesas agrupadas por categoria com percentual.
  ReportByCategoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportByCategoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportByCategoryHash();

  @$internal
  @override
  $FutureProviderElement<List<CategoryExpense>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<CategoryExpense>> create(Ref ref) {
    return reportByCategory(ref);
  }
}

String _$reportByCategoryHash() => r'710de3aefd923537c6618b4f3a4a6fae8e4eee09';

/// Evolução mensal no período selecionado (mês a mês).

@ProviderFor(reportEvolution)
final reportEvolutionProvider = ReportEvolutionProvider._();

/// Evolução mensal no período selecionado (mês a mês).

final class ReportEvolutionProvider extends $FunctionalProvider<
        AsyncValue<List<MonthlyEvolution>>,
        List<MonthlyEvolution>,
        FutureOr<List<MonthlyEvolution>>>
    with
        $FutureModifier<List<MonthlyEvolution>>,
        $FutureProvider<List<MonthlyEvolution>> {
  /// Evolução mensal no período selecionado (mês a mês).
  ReportEvolutionProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportEvolutionProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportEvolutionHash();

  @$internal
  @override
  $FutureProviderElement<List<MonthlyEvolution>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<MonthlyEvolution>> create(Ref ref) {
    return reportEvolution(ref);
  }
}

String _$reportEvolutionHash() => r'dbfd13cb5d1626ca749a2d2afdd320779fd684c3';
