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

String _$reportFilterHash() => r'3174d68df0f1daff096765fdd4f02cd92360d55f';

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

/// Transações concluídas do período, com os filtros aplicados.
///
/// Pendentes e canceladas ficam de fora, como no resumo da tela inicial.

@ProviderFor(reportTransactions)
final reportTransactionsProvider = ReportTransactionsProvider._();

/// Transações concluídas do período, com os filtros aplicados.
///
/// Pendentes e canceladas ficam de fora, como no resumo da tela inicial.

final class ReportTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Transações concluídas do período, com os filtros aplicados.
  ///
  /// Pendentes e canceladas ficam de fora, como no resumo da tela inicial.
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
    r'3f582a19613302f928c7b2da3d3e835595d10739';

/// O mesmo que [reportTransactions], no período anterior.

@ProviderFor(reportPreviousTransactions)
final reportPreviousTransactionsProvider =
    ReportPreviousTransactionsProvider._();

/// O mesmo que [reportTransactions], no período anterior.

final class ReportPreviousTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// O mesmo que [reportTransactions], no período anterior.
  ReportPreviousTransactionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportPreviousTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportPreviousTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    return reportPreviousTransactions(ref);
  }
}

String _$reportPreviousTransactionsHash() =>
    r'f93c6e6f7450f8456a03856101a054a97173ff98';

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

/// Despesas agrupadas por categoria, ou por subcategoria quando o filtro está
/// numa categoria.

@ProviderFor(reportByCategory)
final reportByCategoryProvider = ReportByCategoryProvider._();

/// Despesas agrupadas por categoria, ou por subcategoria quando o filtro está
/// numa categoria.

final class ReportByCategoryProvider extends $FunctionalProvider<
        AsyncValue<List<CategoryExpense>>,
        List<CategoryExpense>,
        FutureOr<List<CategoryExpense>>>
    with
        $FutureModifier<List<CategoryExpense>>,
        $FutureProvider<List<CategoryExpense>> {
  /// Despesas agrupadas por categoria, ou por subcategoria quando o filtro está
  /// numa categoria.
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

String _$reportByCategoryHash() => r'ed984f5c8ecd54af0fff6a8413eaa931a8df6b38';

/// Subcategorias com as maiores despesas do período, em todas as categorias,
/// cada uma com o nome da categoria principal.

@ProviderFor(reportTopSubcategories)
final reportTopSubcategoriesProvider = ReportTopSubcategoriesProvider._();

/// Subcategorias com as maiores despesas do período, em todas as categorias,
/// cada uma com o nome da categoria principal.

final class ReportTopSubcategoriesProvider extends $FunctionalProvider<
        AsyncValue<
            List<
                (
                  String,
                  CategoryExpense,
                )>>,
        List<
            (
              String,
              CategoryExpense,
            )>,
        FutureOr<
            List<
                (
                  String,
                  CategoryExpense,
                )>>>
    with
        $FutureModifier<
            List<
                (
                  String,
                  CategoryExpense,
                )>>,
        $FutureProvider<
            List<
                (
                  String,
                  CategoryExpense,
                )>> {
  /// Subcategorias com as maiores despesas do período, em todas as categorias,
  /// cada uma com o nome da categoria principal.
  ReportTopSubcategoriesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportTopSubcategoriesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportTopSubcategoriesHash();

  @$internal
  @override
  $FutureProviderElement<
      List<
          (
            String,
            CategoryExpense,
          )>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<
      List<
          (
            String,
            CategoryExpense,
          )>> create(Ref ref) {
    return reportTopSubcategories(ref);
  }
}

String _$reportTopSubcategoriesHash() =>
    r'a407043aa60869637cc24b8a758636a196a42e98';

/// Despesas do período ao lado das do período anterior.

@ProviderFor(reportComparison)
final reportComparisonProvider = ReportComparisonProvider._();

/// Despesas do período ao lado das do período anterior.

final class ReportComparisonProvider extends $FunctionalProvider<
        AsyncValue<ReportComparison>,
        ReportComparison,
        FutureOr<ReportComparison>>
    with $FutureModifier<ReportComparison>, $FutureProvider<ReportComparison> {
  /// Despesas do período ao lado das do período anterior.
  ReportComparisonProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reportComparisonProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportComparisonHash();

  @$internal
  @override
  $FutureProviderElement<ReportComparison> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<ReportComparison> create(Ref ref) {
    return reportComparison(ref);
  }
}

String _$reportComparisonHash() => r'4939d35d226831bfae373a25e1dba39fa146435d';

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

String _$reportEvolutionHash() => r'85267921b639fc65312edb29cd31cae779c33dc2';

@ProviderFor(reportEntries)
final reportEntriesProvider = ReportEntriesFamily._();

final class ReportEntriesProvider extends $FunctionalProvider<
        AsyncValue<ReportEntries>, ReportEntries, Stream<ReportEntries>>
    with $FutureModifier<ReportEntries>, $StreamProvider<ReportEntries> {
  ReportEntriesProvider._(
      {required ReportEntriesFamily super.from,
      required ReportTarget super.argument})
      : super(
          retry: null,
          name: r'reportEntriesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reportEntriesHash();

  @override
  String toString() {
    return r'reportEntriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ReportEntries> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<ReportEntries> create(Ref ref) {
    final argument = this.argument as ReportTarget;
    return reportEntries(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReportEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportEntriesHash() => r'93f84b2828ad175f8005275e071363dd582ca6d9';

final class ReportEntriesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ReportEntries>, ReportTarget> {
  ReportEntriesFamily._()
      : super(
          retry: null,
          name: r'reportEntriesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  ReportEntriesProvider call(
    ReportTarget target,
  ) =>
      ReportEntriesProvider._(argument: target, from: this);

  @override
  String toString() => r'reportEntriesProvider';
}
