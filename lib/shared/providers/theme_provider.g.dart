// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gerenciador do tema do aplicativo (claro, escuro, sistema).
///
/// Persiste a preferência em [SharedPreferences] sob [AppConstants.kThemeModeKey].
/// keepAlive: true garante que o estado do tema nunca seja descartado.
///
/// Leitura: ref.watch(themeModeNotifierProvider)
/// Escrita:  ref.read(themeModeNotifierProvider.notifier).setThemeMode(ThemeMode.dark)
/// Toggle:   ref.read(themeModeNotifierProvider.notifier).toggleTheme()

@ProviderFor(ThemeModeNotifier)
final themeModeProvider = ThemeModeNotifierProvider._();

/// Gerenciador do tema do aplicativo (claro, escuro, sistema).
///
/// Persiste a preferência em [SharedPreferences] sob [AppConstants.kThemeModeKey].
/// keepAlive: true garante que o estado do tema nunca seja descartado.
///
/// Leitura: ref.watch(themeModeNotifierProvider)
/// Escrita:  ref.read(themeModeNotifierProvider.notifier).setThemeMode(ThemeMode.dark)
/// Toggle:   ref.read(themeModeNotifierProvider.notifier).toggleTheme()
final class ThemeModeNotifierProvider
    extends $NotifierProvider<ThemeModeNotifier, ThemeMode> {
  /// Gerenciador do tema do aplicativo (claro, escuro, sistema).
  ///
  /// Persiste a preferência em [SharedPreferences] sob [AppConstants.kThemeModeKey].
  /// keepAlive: true garante que o estado do tema nunca seja descartado.
  ///
  /// Leitura: ref.watch(themeModeNotifierProvider)
  /// Escrita:  ref.read(themeModeNotifierProvider.notifier).setThemeMode(ThemeMode.dark)
  /// Toggle:   ref.read(themeModeNotifierProvider.notifier).toggleTheme()
  ThemeModeNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'themeModeProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$themeModeNotifierHash();

  @$internal
  @override
  ThemeModeNotifier create() => ThemeModeNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$themeModeNotifierHash() => r'84bc0aa80b8613271e977905aaf803dd5a3157a5';

/// Gerenciador do tema do aplicativo (claro, escuro, sistema).
///
/// Persiste a preferência em [SharedPreferences] sob [AppConstants.kThemeModeKey].
/// keepAlive: true garante que o estado do tema nunca seja descartado.
///
/// Leitura: ref.watch(themeModeNotifierProvider)
/// Escrita:  ref.read(themeModeNotifierProvider.notifier).setThemeMode(ThemeMode.dark)
/// Toggle:   ref.read(themeModeNotifierProvider.notifier).toggleTheme()

abstract class _$ThemeModeNotifier extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<ThemeMode, ThemeMode>, ThemeMode, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
