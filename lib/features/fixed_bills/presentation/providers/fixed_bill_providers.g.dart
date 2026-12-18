// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_bill_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(fixedBillDataSource)
final fixedBillDataSourceProvider = FixedBillDataSourceProvider._();

final class FixedBillDataSourceProvider extends $FunctionalProvider<
    FixedBillDataSource,
    FixedBillDataSource,
    FixedBillDataSource> with $Provider<FixedBillDataSource> {
  FixedBillDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'fixedBillDataSourceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$fixedBillDataSourceHash();

  @$internal
  @override
  $ProviderElement<FixedBillDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FixedBillDataSource create(Ref ref) {
    return fixedBillDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FixedBillDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FixedBillDataSource>(value),
    );
  }
}

String _$fixedBillDataSourceHash() =>
    r'c06c5d930b63ab411cb4c1b71e0fab516da69147';

/// Todas as contas fixas (ativas e inativas), por nome.

@ProviderFor(watchFixedBills)
final watchFixedBillsProvider = WatchFixedBillsProvider._();

/// Todas as contas fixas (ativas e inativas), por nome.

final class WatchFixedBillsProvider extends $FunctionalProvider<
        AsyncValue<List<FixedBill>>, List<FixedBill>, Stream<List<FixedBill>>>
    with $FutureModifier<List<FixedBill>>, $StreamProvider<List<FixedBill>> {
  /// Todas as contas fixas (ativas e inativas), por nome.
  WatchFixedBillsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'watchFixedBillsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchFixedBillsHash();

  @$internal
  @override
  $StreamProviderElement<List<FixedBill>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<FixedBill>> create(Ref ref) {
    return watchFixedBills(ref);
  }
}

String _$watchFixedBillsHash() => r'029eef01f3029b1c85dec9c5846797213d76528e';

/// Lançamentos do período financeiro de [month].

@ProviderFor(periodTransactions)
final periodTransactionsProvider = PeriodTransactionsFamily._();

/// Lançamentos do período financeiro de [month].

final class PeriodTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Lançamentos do período financeiro de [month].
  PeriodTransactionsProvider._(
      {required PeriodTransactionsFamily super.from,
      required DateTime super.argument})
      : super(
          retry: null,
          name: r'periodTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$periodTransactionsHash();

  @override
  String toString() {
    return r'periodTransactionsProvider'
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
    final argument = this.argument as DateTime;
    return periodTransactions(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PeriodTransactionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$periodTransactionsHash() =>
    r'0748a518bcefa964fd7b900f67a2e1f430a22815';

/// Lançamentos do período financeiro de [month].

final class PeriodTransactionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Transaction>>, DateTime> {
  PeriodTransactionsFamily._()
      : super(
          retry: null,
          name: r'periodTransactionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Lançamentos do período financeiro de [month].

  PeriodTransactionsProvider call(
    DateTime month,
  ) =>
      PeriodTransactionsProvider._(argument: month, from: this);

  @override
  String toString() => r'periodTransactionsProvider';
}

/// Previsto x pago das contas ativas no período de [month].

@ProviderFor(billStatusList)
final billStatusListProvider = BillStatusListFamily._();

/// Previsto x pago das contas ativas no período de [month].

final class BillStatusListProvider extends $FunctionalProvider<
    AsyncValue<List<BillStatus>>,
    AsyncValue<List<BillStatus>>,
    AsyncValue<List<BillStatus>>> with $Provider<AsyncValue<List<BillStatus>>> {
  /// Previsto x pago das contas ativas no período de [month].
  BillStatusListProvider._(
      {required BillStatusListFamily super.from,
      required DateTime super.argument})
      : super(
          retry: null,
          name: r'billStatusListProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$billStatusListHash();

  @override
  String toString() {
    return r'billStatusListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<BillStatus>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<List<BillStatus>> create(Ref ref) {
    final argument = this.argument as DateTime;
    return billStatusList(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<BillStatus>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<BillStatus>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BillStatusListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$billStatusListHash() => r'c4c20dfb835a18ec42718a4d5350602bb10c91a1';

/// Previsto x pago das contas ativas no período de [month].

final class BillStatusListFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<BillStatus>>, DateTime> {
  BillStatusListFamily._()
      : super(
          retry: null,
          name: r'billStatusListProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Previsto x pago das contas ativas no período de [month].

  BillStatusListProvider call(
    DateTime month,
  ) =>
      BillStatusListProvider._(argument: month, from: this);

  @override
  String toString() => r'billStatusListProvider';
}

/// Lançamentos dos 12 períodos de [year].

@ProviderFor(yearTransactions)
final yearTransactionsProvider = YearTransactionsFamily._();

/// Lançamentos dos 12 períodos de [year].

final class YearTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Lançamentos dos 12 períodos de [year].
  YearTransactionsProvider._(
      {required YearTransactionsFamily super.from, required int super.argument})
      : super(
          retry: null,
          name: r'yearTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$yearTransactionsHash();

  @override
  String toString() {
    return r'yearTransactionsProvider'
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
    final argument = this.argument as int;
    return yearTransactions(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is YearTransactionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$yearTransactionsHash() => r'817b66bb3310e2c9cc037880d32a4e91e02cf63b';

/// Lançamentos dos 12 períodos de [year].

final class YearTransactionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Transaction>>, int> {
  YearTransactionsFamily._()
      : super(
          retry: null,
          name: r'yearTransactionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Lançamentos dos 12 períodos de [year].

  YearTransactionsProvider call(
    int year,
  ) =>
      YearTransactionsProvider._(argument: year, from: this);

  @override
  String toString() => r'yearTransactionsProvider';
}

/// Resumo anual: entradas, saídas, sobra e previsto x pago por conta.

@ProviderFor(annualSummary)
final annualSummaryProvider = AnnualSummaryFamily._();

/// Resumo anual: entradas, saídas, sobra e previsto x pago por conta.

final class AnnualSummaryProvider extends $FunctionalProvider<
    AsyncValue<AnnualSummary>,
    AsyncValue<AnnualSummary>,
    AsyncValue<AnnualSummary>> with $Provider<AsyncValue<AnnualSummary>> {
  /// Resumo anual: entradas, saídas, sobra e previsto x pago por conta.
  AnnualSummaryProvider._(
      {required AnnualSummaryFamily super.from, required int super.argument})
      : super(
          retry: null,
          name: r'annualSummaryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$annualSummaryHash();

  @override
  String toString() {
    return r'annualSummaryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<AnnualSummary>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<AnnualSummary> create(Ref ref) {
    final argument = this.argument as int;
    return annualSummary(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<AnnualSummary> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<AnnualSummary>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AnnualSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$annualSummaryHash() => r'692e796f7c32bb5af8b769725a6d55f0ce8e382c';

/// Resumo anual: entradas, saídas, sobra e previsto x pago por conta.

final class AnnualSummaryFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<AnnualSummary>, int> {
  AnnualSummaryFamily._()
      : super(
          retry: null,
          name: r'annualSummaryProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Resumo anual: entradas, saídas, sobra e previsto x pago por conta.

  AnnualSummaryProvider call(
    int year,
  ) =>
      AnnualSummaryProvider._(argument: year, from: this);

  @override
  String toString() => r'annualSummaryProvider';
}
