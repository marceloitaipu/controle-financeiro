// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insight_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Stream de transações do mês atual, usadas para apurar a principal categoria.

@ProviderFor(currentMonthTransactions)
final currentMonthTransactionsProvider = CurrentMonthTransactionsProvider._();

/// Stream de transações do mês atual, usadas para apurar a principal categoria.

final class CurrentMonthTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Stream de transações do mês atual, usadas para apurar a principal categoria.
  CurrentMonthTransactionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentMonthTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentMonthTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    return currentMonthTransactions(ref);
  }
}

String _$currentMonthTransactionsHash() =>
    r'3de3af8632a0dee9dd0a2e44bf7640b9619f975d';

/// Gera a lista de insights financeiros para o usuário no mês corrente.
///
/// Agrega dados de orçamentos, metas, resumo mensal e transações para
/// produzir análises automáticas, ordenadas por severidade decrescente.

@ProviderFor(currentMonthInsights)
final currentMonthInsightsProvider = CurrentMonthInsightsProvider._();

/// Gera a lista de insights financeiros para o usuário no mês corrente.
///
/// Agrega dados de orçamentos, metas, resumo mensal e transações para
/// produzir análises automáticas, ordenadas por severidade decrescente.

final class CurrentMonthInsightsProvider extends $FunctionalProvider<
        AsyncValue<List<Insight>>, List<Insight>, FutureOr<List<Insight>>>
    with $FutureModifier<List<Insight>>, $FutureProvider<List<Insight>> {
  /// Gera a lista de insights financeiros para o usuário no mês corrente.
  ///
  /// Agrega dados de orçamentos, metas, resumo mensal e transações para
  /// produzir análises automáticas, ordenadas por severidade decrescente.
  CurrentMonthInsightsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentMonthInsightsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentMonthInsightsHash();

  @$internal
  @override
  $FutureProviderElement<List<Insight>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Insight>> create(Ref ref) {
    return currentMonthInsights(ref);
  }
}

String _$currentMonthInsightsHash() =>
    r'884330e75c12bec39e8096614418eac7529539e3';
