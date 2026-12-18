// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Controla o mês de referência exibido no dashboard.
/// Inicializa com o mês atual e não permite navegar para o futuro.
/// Controla o período (mês do salário) exibido no dashboard.
/// Inicializa com o período atual e não permite navegar para o futuro.

@ProviderFor(SelectedMonthNotifier)
final selectedMonthProvider = SelectedMonthNotifierProvider._();

/// Controla o mês de referência exibido no dashboard.
/// Inicializa com o mês atual e não permite navegar para o futuro.
/// Controla o período (mês do salário) exibido no dashboard.
/// Inicializa com o período atual e não permite navegar para o futuro.
final class SelectedMonthNotifierProvider
    extends $NotifierProvider<SelectedMonthNotifier, DateTime> {
  /// Controla o mês de referência exibido no dashboard.
  /// Inicializa com o mês atual e não permite navegar para o futuro.
  /// Controla o período (mês do salário) exibido no dashboard.
  /// Inicializa com o período atual e não permite navegar para o futuro.
  SelectedMonthNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'selectedMonthProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$selectedMonthNotifierHash();

  @$internal
  @override
  SelectedMonthNotifier create() => SelectedMonthNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$selectedMonthNotifierHash() =>
    r'114af2f3be49d416cf1bed4fb3b04a4aff5ba7f2';

/// Controla o mês de referência exibido no dashboard.
/// Inicializa com o mês atual e não permite navegar para o futuro.
/// Controla o período (mês do salário) exibido no dashboard.
/// Inicializa com o período atual e não permite navegar para o futuro.

abstract class _$SelectedMonthNotifier extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<DateTime, DateTime>, DateTime, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Controla se o saldo total é exibido ou ocultado (•••••).

@ProviderFor(BalanceVisibilityNotifier)
final balanceVisibilityProvider = BalanceVisibilityNotifierProvider._();

/// Controla se o saldo total é exibido ou ocultado (•••••).
final class BalanceVisibilityNotifierProvider
    extends $NotifierProvider<BalanceVisibilityNotifier, bool> {
  /// Controla se o saldo total é exibido ou ocultado (•••••).
  BalanceVisibilityNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'balanceVisibilityProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$balanceVisibilityNotifierHash();

  @$internal
  @override
  BalanceVisibilityNotifier create() => BalanceVisibilityNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$balanceVisibilityNotifierHash() =>
    r'824d6767e83d9df257a7662565e68b47cb0a3181';

/// Controla se o saldo total é exibido ou ocultado (•••••).

abstract class _$BalanceVisibilityNotifier extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
