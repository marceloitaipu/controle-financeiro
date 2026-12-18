// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gerenciador das preferências de notificação do usuário.
///
/// Persiste cada preferência em [SharedPreferences] de forma imediata.
/// O agendamento/cancelamento dos alertas é delegado ao
/// [notificationSchedulerProvider], que reage automaticamente às mudanças
/// de estado deste notifier.

@ProviderFor(NotificationPreferencesNotifier)
final notificationPreferencesProvider =
    NotificationPreferencesNotifierProvider._();

/// Gerenciador das preferências de notificação do usuário.
///
/// Persiste cada preferência em [SharedPreferences] de forma imediata.
/// O agendamento/cancelamento dos alertas é delegado ao
/// [notificationSchedulerProvider], que reage automaticamente às mudanças
/// de estado deste notifier.
final class NotificationPreferencesNotifierProvider extends $NotifierProvider<
    NotificationPreferencesNotifier, NotificationPreferences> {
  /// Gerenciador das preferências de notificação do usuário.
  ///
  /// Persiste cada preferência em [SharedPreferences] de forma imediata.
  /// O agendamento/cancelamento dos alertas é delegado ao
  /// [notificationSchedulerProvider], que reage automaticamente às mudanças
  /// de estado deste notifier.
  NotificationPreferencesNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'notificationPreferencesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$notificationPreferencesNotifierHash();

  @$internal
  @override
  NotificationPreferencesNotifier create() => NotificationPreferencesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPreferences>(value),
    );
  }
}

String _$notificationPreferencesNotifierHash() =>
    r'835d398d1514ed9e49caee6ea4631a9db5718330';

/// Gerenciador das preferências de notificação do usuário.
///
/// Persiste cada preferência em [SharedPreferences] de forma imediata.
/// O agendamento/cancelamento dos alertas é delegado ao
/// [notificationSchedulerProvider], que reage automaticamente às mudanças
/// de estado deste notifier.

abstract class _$NotificationPreferencesNotifier
    extends $Notifier<NotificationPreferences> {
  NotificationPreferences build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<NotificationPreferences, NotificationPreferences>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<NotificationPreferences, NotificationPreferences>,
        NotificationPreferences,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
