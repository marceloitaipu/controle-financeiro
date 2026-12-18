// lib/core/observers/app_provider_observer.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/app_logger.dart';

/// Observa o ciclo de vida dos providers Riverpod.
/// Registrado no [ProviderScope] apenas em [kDebugMode].
/// Útil para diagnosticar providers que não estão sendo criados/dispostos
/// como esperado, ou que estão lançando erros silenciosamente.
final class AppProviderObserver extends ProviderObserver {
  const AppProviderObserver();

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    AppLogger.debug('[Riverpod] ← ${_name(context)}');
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    // Só loga se o valor realmente mudou (evita spam em providers de stream)
    if (previousValue != newValue) {
      AppLogger.debug('[Riverpod] ↺ ${_name(context)}');
    }
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    AppLogger.debug('[Riverpod] × ${_name(context)}');
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    AppLogger.error(
      '[Riverpod] ✕ error in ${_name(context)}',
      error,
      stackTrace,
    );
  }

  String _name(ProviderObserverContext context) =>
      context.provider.name ?? context.provider.runtimeType.toString();
}
