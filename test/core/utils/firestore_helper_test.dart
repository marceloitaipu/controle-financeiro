// test/core/utils/firestore_helper_test.dart

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:controle_financeiro/core/errors/app_exception.dart';
import 'package:controle_financeiro/core/utils/firestore_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('confirmOrQueue', () {
    testWidgets('sem resposta do servidor, termina e não trava a tela',
        (tester) async {
      var done = false;
      unawaited(
        confirmOrQueue(Completer<void>().future).then((_) => done = true),
      );

      await tester.pump(const Duration(seconds: 4));
      expect(done, isFalse);
      await tester.pump(const Duration(seconds: 2));
      expect(done, isTrue);
    });

    testWidgets('recusa que chega depois do prazo é avisada', (tester) async {
      final write = Completer<void>();
      final rejected = <int>[];
      addTearDown(rejectedWrites.listen(rejected.add).cancel);
      unawaited(confirmOrQueue(write.future));

      await tester.pump(const Duration(seconds: 6));
      expect(rejected, isEmpty);
      write.completeError(StateError('recusado'));
      await tester.pump();
      expect(rejected, hasLength(1));
    });

    test('repassa a recusa do servidor', () {
      expect(
        confirmOrQueue(Future.error(StateError('recusado'))),
        throwsStateError,
      );
    });
  });

  group('onServer', () {
    testWidgets('sem resposta, vira erro de conexão', (tester) async {
      Object? error;
      unawaited(
        onServer(() => Completer<void>().future)
            .then<void>((_) {}, onError: (Object e) => error = e),
      );

      await tester.pump(const Duration(seconds: 21));
      expect(error, isA<NetworkException>());
    });

    test('"unavailable" vira erro de conexão; os outros passam', () {
      FirebaseException failure(String code) =>
          FirebaseException(plugin: 'cloud_firestore', code: code);

      expect(
        onServer<void>(() => Future.error(failure('unavailable'))),
        throwsA(isA<NetworkException>()),
      );
      expect(
        onServer<void>(() => Future.error(failure('permission-denied'))),
        throwsA(isA<FirebaseException>()),
      );
    });
  });
}
