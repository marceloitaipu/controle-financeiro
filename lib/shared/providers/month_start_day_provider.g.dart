// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_start_day_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Dia em que começa o período financeiro (1 = mês de calendário).
///
/// Padrão: dia 25 ([AppConstants.kDefaultMonthStartDay]). Persistido em
/// [SharedPreferences]. Ex.: 25 faz o período de dezembro ir de
/// 25/12 a 24/01. Ver [FinancialPeriod].

@ProviderFor(MonthStartDay)
final monthStartDayProvider = MonthStartDayProvider._();

/// Dia em que começa o período financeiro (1 = mês de calendário).
///
/// Padrão: dia 25 ([AppConstants.kDefaultMonthStartDay]). Persistido em
/// [SharedPreferences]. Ex.: 25 faz o período de dezembro ir de
/// 25/12 a 24/01. Ver [FinancialPeriod].
final class MonthStartDayProvider
    extends $NotifierProvider<MonthStartDay, int> {
  /// Dia em que começa o período financeiro (1 = mês de calendário).
  ///
  /// Padrão: dia 25 ([AppConstants.kDefaultMonthStartDay]). Persistido em
  /// [SharedPreferences]. Ex.: 25 faz o período de dezembro ir de
  /// 25/12 a 24/01. Ver [FinancialPeriod].
  MonthStartDayProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'monthStartDayProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$monthStartDayHash();

  @$internal
  @override
  MonthStartDay create() => MonthStartDay();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$monthStartDayHash() => r'9f8bfdd0497e42a14a22d072576a8d6b63ac0c36';

/// Dia em que começa o período financeiro (1 = mês de calendário).
///
/// Padrão: dia 25 ([AppConstants.kDefaultMonthStartDay]). Persistido em
/// [SharedPreferences]. Ex.: 25 faz o período de dezembro ir de
/// 25/12 a 24/01. Ver [FinancialPeriod].

abstract class _$MonthStartDay extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element = ref.element
        as $ClassProviderElement<AnyNotifier<int, int>, int, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
