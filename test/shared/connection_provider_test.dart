// test/shared/connection_provider_test.dart

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:controle_financeiro/shared/providers/connection_provider.dart';
import 'package:controle_financeiro/shared/providers/firebase_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// ignore: subtype_of_sealed_class
class _MockDocRef extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _MockSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

class _MockMetadata extends Mock implements SnapshotMetadata {}

void main() {
  late StreamController<DocumentSnapshot<Map<String, dynamic>>> stream;
  late ProviderContainer container;

  DocumentSnapshot<Map<String, dynamic>> snapshot({required bool fromCache}) {
    final metadata = _MockMetadata();
    when(() => metadata.isFromCache).thenReturn(fromCache);
    final snap = _MockSnapshot();
    when(() => snap.metadata).thenReturn(metadata);
    return snap;
  }

  void start({String? uid = 'user-1'}) {
    stream = StreamController();
    final ref = _MockDocRef();
    when(() => ref.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => stream.stream);
    container = ProviderContainer(
      overrides: [
        currentUserIdOrNullProvider.overrideWithValue(uid),
        currentUserRefProvider.overrideWithValue(ref),
      ],
    );
    container.listen(serverOfflineProvider, (_, __) {});
  }

  bool offline() => container.read(serverOfflineProvider);

  testWidgets('avisa quando só chegam dados do aparelho e some ao reconectar',
      (tester) async {
    start();
    stream.add(snapshot(fromCache: true));
    await tester.pump(const Duration(seconds: 5));
    expect(offline(), isFalse, reason: 'ainda pode ser só a abertura');

    await tester.pump(const Duration(seconds: 2));
    expect(offline(), isTrue);

    stream.add(snapshot(fromCache: false));
    await tester.pump();
    expect(offline(), isFalse);
    container.dispose();
  });

  testWidgets('não avisa quando o servidor responde a tempo', (tester) async {
    start();
    stream.add(snapshot(fromCache: true));
    await tester.pump(const Duration(seconds: 1));
    stream.add(snapshot(fromCache: false));
    await tester.pump(const Duration(seconds: 30));
    expect(offline(), isFalse);
    container.dispose();
  });

  testWidgets('não avisa sem login', (tester) async {
    start(uid: null);
    await tester.pump(const Duration(seconds: 30));
    expect(offline(), isFalse);
    container.dispose();
  });
}
