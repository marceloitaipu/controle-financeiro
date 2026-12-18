// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider do GoRouter — instância única (keepAlive: true).
///
/// Usa [_RouterAuthNotifier] com [GoRouter.refreshListenable] para reagir
/// a mudanças de autenticação sem recriar o GoRouter. Isso preserva o
/// histórico de navegação e evita flashes visuais ao fazer login/logout.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Provider do GoRouter — instância única (keepAlive: true).
///
/// Usa [_RouterAuthNotifier] com [GoRouter.refreshListenable] para reagir
/// a mudanças de autenticação sem recriar o GoRouter. Isso preserva o
/// histórico de navegação e evita flashes visuais ao fazer login/logout.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Provider do GoRouter — instância única (keepAlive: true).
  ///
  /// Usa [_RouterAuthNotifier] com [GoRouter.refreshListenable] para reagir
  /// a mudanças de autenticação sem recriar o GoRouter. Isso preserva o
  /// histórico de navegação e evita flashes visuais ao fazer login/logout.
  AppRouterProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appRouterProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'd50da110dc7d1c18af43b18ebefca1cfc7b31108';
