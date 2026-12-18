// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gerenciador da preferência de moeda do usuário.
///
/// Persiste em [SharedPreferences] sob [AppConstants.kCurrencyKey].
/// keepAlive: true — mantém o estado durante toda a sessão.
///
/// Leitura: `ref.watch(currencyNotifierProvider)`
/// Escrita:  `ref.read(currencyNotifierProvider.notifier).setCurrency(CurrencyOption.usd)`

@ProviderFor(CurrencyNotifier)
final currencyProvider = CurrencyNotifierProvider._();

/// Gerenciador da preferência de moeda do usuário.
///
/// Persiste em [SharedPreferences] sob [AppConstants.kCurrencyKey].
/// keepAlive: true — mantém o estado durante toda a sessão.
///
/// Leitura: `ref.watch(currencyNotifierProvider)`
/// Escrita:  `ref.read(currencyNotifierProvider.notifier).setCurrency(CurrencyOption.usd)`
final class CurrencyNotifierProvider
    extends $NotifierProvider<CurrencyNotifier, CurrencyOption> {
  /// Gerenciador da preferência de moeda do usuário.
  ///
  /// Persiste em [SharedPreferences] sob [AppConstants.kCurrencyKey].
  /// keepAlive: true — mantém o estado durante toda a sessão.
  ///
  /// Leitura: `ref.watch(currencyNotifierProvider)`
  /// Escrita:  `ref.read(currencyNotifierProvider.notifier).setCurrency(CurrencyOption.usd)`
  CurrencyNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currencyProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currencyNotifierHash();

  @$internal
  @override
  CurrencyNotifier create() => CurrencyNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CurrencyOption value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CurrencyOption>(value),
    );
  }
}

String _$currencyNotifierHash() => r'76da8a7ad4a43ecd1c6d82cdf3ba5399f348a49b';

/// Gerenciador da preferência de moeda do usuário.
///
/// Persiste em [SharedPreferences] sob [AppConstants.kCurrencyKey].
/// keepAlive: true — mantém o estado durante toda a sessão.
///
/// Leitura: `ref.watch(currencyNotifierProvider)`
/// Escrita:  `ref.read(currencyNotifierProvider.notifier).setCurrency(CurrencyOption.usd)`

abstract class _$CurrencyNotifier extends $Notifier<CurrencyOption> {
  CurrencyOption build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CurrencyOption, CurrencyOption>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<CurrencyOption, CurrencyOption>,
        CurrencyOption,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
