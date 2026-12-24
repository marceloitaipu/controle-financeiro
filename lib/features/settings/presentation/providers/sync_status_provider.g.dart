// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Pergunta direto ao servidor, sem usar o que está guardado no aparelho.

@ProviderFor(syncStatus)
final syncStatusProvider = SyncStatusProvider._();

/// Pergunta direto ao servidor, sem usar o que está guardado no aparelho.

final class SyncStatusProvider extends $FunctionalProvider<
        AsyncValue<SyncStatus>, SyncStatus, FutureOr<SyncStatus>>
    with $FutureModifier<SyncStatus>, $FutureProvider<SyncStatus> {
  /// Pergunta direto ao servidor, sem usar o que está guardado no aparelho.
  SyncStatusProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'syncStatusProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$syncStatusHash();

  @$internal
  @override
  $FutureProviderElement<SyncStatus> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SyncStatus> create(Ref ref) {
    return syncStatus(ref);
  }
}

String _$syncStatusHash() => r'aad58e5ecb32f6a2aea29d9898d82cd23b5fbffb';
