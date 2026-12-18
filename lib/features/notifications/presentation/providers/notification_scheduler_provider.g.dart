// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_scheduler_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Agendador reativo de notificações locais.
///
/// Observa as preferências e as contas fixas e reagenda ou cancela o
/// lembrete diário, o relatório semanal e os avisos de vencimento sempre
/// que algo muda (por exemplo, ao pagar uma conta o aviso dela some).
///
/// Deve ser assistido (watched) em um widget de vida longa — ex: [HomePage] —
/// para garantir que o agendamento ocorra ao abrir o app.

@ProviderFor(notificationScheduler)
final notificationSchedulerProvider = NotificationSchedulerProvider._();

/// Agendador reativo de notificações locais.
///
/// Observa as preferências e as contas fixas e reagenda ou cancela o
/// lembrete diário, o relatório semanal e os avisos de vencimento sempre
/// que algo muda (por exemplo, ao pagar uma conta o aviso dela some).
///
/// Deve ser assistido (watched) em um widget de vida longa — ex: [HomePage] —
/// para garantir que o agendamento ocorra ao abrir o app.

final class NotificationSchedulerProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Agendador reativo de notificações locais.
  ///
  /// Observa as preferências e as contas fixas e reagenda ou cancela o
  /// lembrete diário, o relatório semanal e os avisos de vencimento sempre
  /// que algo muda (por exemplo, ao pagar uma conta o aviso dela some).
  ///
  /// Deve ser assistido (watched) em um widget de vida longa — ex: [HomePage] —
  /// para garantir que o agendamento ocorra ao abrir o app.
  NotificationSchedulerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'notificationSchedulerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$notificationSchedulerHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return notificationScheduler(ref);
  }
}

String _$notificationSchedulerHash() =>
    r'6f6e0d2a87bec571083d27c717ce5795fd64d5e5';
