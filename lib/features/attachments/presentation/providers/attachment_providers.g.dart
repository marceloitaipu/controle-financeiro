// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider do repositório de anexos — singleton durante o ciclo de vida do app.

@ProviderFor(attachmentRepository)
final attachmentRepositoryProvider = AttachmentRepositoryProvider._();

/// Provider do repositório de anexos — singleton durante o ciclo de vida do app.

final class AttachmentRepositoryProvider extends $FunctionalProvider<
    AttachmentRepository,
    AttachmentRepository,
    AttachmentRepository> with $Provider<AttachmentRepository> {
  /// Provider do repositório de anexos — singleton durante o ciclo de vida do app.
  AttachmentRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'attachmentRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$attachmentRepositoryHash();

  @$internal
  @override
  $ProviderElement<AttachmentRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AttachmentRepository create(Ref ref) {
    return attachmentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttachmentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttachmentRepository>(value),
    );
  }
}

String _$attachmentRepositoryHash() =>
    r'b5cfc12d17592ede17f63f75ae4967c9fe7c75ea';
