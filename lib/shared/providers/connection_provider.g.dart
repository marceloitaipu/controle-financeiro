// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Se o app está há alguns segundos sem falar com o servidor.
///
/// Sem conexão, o Firestore mostra o que está guardado no aparelho e não
/// avisa: uma lista que nunca foi baixada aparece vazia, como se não houvesse
/// nada cadastrado.

@ProviderFor(ServerOffline)
final serverOfflineProvider = ServerOfflineProvider._();

/// Se o app está há alguns segundos sem falar com o servidor.
///
/// Sem conexão, o Firestore mostra o que está guardado no aparelho e não
/// avisa: uma lista que nunca foi baixada aparece vazia, como se não houvesse
/// nada cadastrado.
final class ServerOfflineProvider
    extends $NotifierProvider<ServerOffline, bool> {
  /// Se o app está há alguns segundos sem falar com o servidor.
  ///
  /// Sem conexão, o Firestore mostra o que está guardado no aparelho e não
  /// avisa: uma lista que nunca foi baixada aparece vazia, como se não houvesse
  /// nada cadastrado.
  ServerOfflineProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'serverOfflineProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$serverOfflineHash();

  @$internal
  @override
  ServerOffline create() => ServerOffline();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$serverOfflineHash() => r'a89801b835cba55bae6417fab07d93fb94ae5a0a';

/// Se o app está há alguns segundos sem falar com o servidor.
///
/// Sem conexão, o Firestore mostra o que está guardado no aparelho e não
/// avisa: uma lista que nunca foi baixada aparece vazia, como se não houvesse
/// nada cadastrado.

abstract class _$ServerOffline extends $Notifier<bool> {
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
