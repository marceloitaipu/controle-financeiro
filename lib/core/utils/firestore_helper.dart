// lib/core/utils/firestore_helper.dart

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart'
    show FieldValue, FirebaseException;

import '../errors/app_exception.dart';
import '../errors/failure.dart';
import 'app_logger.dart';

/// Mixin utilitário para mapeamento de [AppException] → [Failure].
/// Inclua nos Repositories: `with FirestoreExceptionMapper`.
mixin FirestoreExceptionMapper {
  Failure mapException(AppException e) => switch (e) {
        AuthException() => AuthFailure(e.message),
        NotFoundException() => NotFoundFailure(e.message),
        NetworkException() => NetworkFailure(e.message),
        ValidationException() => ValidationFailure(e.message),
        ConflictException() => ConflictFailure(e.message),
        StorageException() => StorageFailure(e.message),
        CancelledException() => CancelledFailure(e.message),
        UnexpectedException() => UnexpectedFailure(e.message),
      };

  /// Loga e retorna [UnexpectedFailure] para erros não mapeados.
  Failure mapUnexpected(Object e, StackTrace st, String context) {
    AppLogger.error(context, e, st);
    return const UnexpectedFailure();
  }
}

/// Dados para um `update` em que cada campo de [optional] ausente em [data]
/// é apagado do documento. Sem isso, esvaziar um campo (ex.: as notas) não
/// teria efeito, porque `update` só mexe nos campos que recebe.
Map<String, dynamic> clearMissing(
  Map<String, dynamic> data,
  List<String> optional,
) =>
    {
      for (final field in optional)
        if (!data.containsKey(field)) field: FieldValue.delete(),
      ...data,
    };

/// Quanto esperar o servidor confirmar uma gravação simples.
const _confirmWait = Duration(seconds: 5);

/// Quanto esperar uma operação que só vale com o servidor.
const _serverWait = Duration(seconds: 20);

/// Espera o servidor confirmar [write], mas não para sempre.
///
/// Sem conexão, o Firestore já aplicou a gravação no aparelho e vai enviá-la
/// quando a internet voltar, só que o `Future` nunca termina, e a tela ficaria
/// parada. Um erro do servidor (ex.: regra de segurança) continua chegando:
/// dentro do prazo, por exceção; depois dele, por [rejectedWrites].
Future<void> confirmOrQueue(Future<void> write) {
  var queued = false;
  return write.catchError((Object e, StackTrace st) {
    if (!queued) Error.throwWithStackTrace(e, st);
    AppLogger.error('Gravação em fila recusada', e, st);
    _rejectedWrites.add(++_rejectedCount);
  }).timeout(_confirmWait, onTimeout: () => queued = true);
}

final _rejectedWrites = StreamController<int>.broadcast();
int _rejectedCount = 0;

/// Avisa cada gravação recusada pelo servidor depois que a tela já a deu como
/// salva. O Firestore a desfaz no aparelho, e sem aviso ela só sumiria.
Stream<int> get rejectedWrites => _rejectedWrites.stream;

/// Executa uma transação do Firestore, que não funciona sem conexão.
/// Lança [NetworkException] quando o servidor não responde. O prazo não cancela
/// a operação, que ainda pode ser concluída: repeti-la precisa ser inofensivo.
Future<T> onServer<T>(Future<T> Function() operation) async {
  try {
    return await operation().timeout(_serverWait);
  } on TimeoutException {
    throw const NetworkException();
  } on FirebaseException catch (e) {
    if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
      throw const NetworkException();
    }
    rethrow;
  }
}
