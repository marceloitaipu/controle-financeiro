// lib/shared/providers/connection_provider.dart

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/utils/firestore_helper.dart' as firestore;
import 'firebase_providers.dart';

part 'connection_provider.g.dart';

/// Gravações que o servidor recusou depois de a tela já as dar como salvas.
@Riverpod(keepAlive: true)
Stream<int> rejectedWrites(Ref ref) => firestore.rejectedWrites;

/// Se o app está há alguns segundos sem falar com o servidor.
///
/// Sem conexão, o Firestore mostra o que está guardado no aparelho e não
/// avisa: uma lista que nunca foi baixada aparece vazia, como se não houvesse
/// nada cadastrado.
@Riverpod(keepAlive: true)
class ServerOffline extends _$ServerOffline {
  /// Ao abrir uma tela, os dados do aparelho sempre chegam antes dos do
  /// servidor; só depois deste tempo é falta de conexão.
  static const grace = Duration(seconds: 6);

  @override
  bool build() {
    if (ref.watch(currentUserIdOrNullProvider) == null) return false;

    Timer? timer;
    void waitServer() =>
        timer ??= Timer(grace, () => state = true);
    void reached() {
      timer?.cancel();
      timer = null;
      if (state) state = false;
    }

    final sub = ref
        .watch(currentUserRefProvider)
        .snapshots(includeMetadataChanges: true)
        .listen(
          (doc) => doc.metadata.isFromCache ? waitServer() : reached(),
          onError: (_) => waitServer(),
        );
    ref.onDispose(() {
      timer?.cancel();
      sub.cancel();
    });
    waitServer();
    return false;
  }
}
