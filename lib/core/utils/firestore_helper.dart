// lib/core/utils/firestore_helper.dart

import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;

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
