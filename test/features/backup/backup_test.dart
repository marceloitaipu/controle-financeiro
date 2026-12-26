import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:controle_financeiro/core/errors/app_exception.dart';
import 'package:controle_financeiro/features/backup/data/backup_service.dart';
import 'package:controle_financeiro/features/backup/domain/backup_file.dart';
import 'package:controle_financeiro/features/backup/domain/data_snapshot.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A versão falsa do Firestore não tem fila de gravações.
class _Firestore extends FakeFirebaseFirestore {
  @override
  Future<void> waitForPendingWrites() async {}
}

void main() {
  late FakeFirebaseFirestore db;
  late DocumentReference<Map<String, dynamic>> user;
  late BackupService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'month_start_day': 25});
    db = _Firestore();
    user = db.collection('users').doc('u');
    service = BackupService(db, 'u', await SharedPreferences.getInstance());

    await user.set({'name': 'Teste', 'createdAt': Timestamp(5, 123456000)});
    await user
        .collection('accounts')
        .doc('a')
        .set({'name': 'Conta', 'balance': 12345, 'nota': null});
    await user.collection('categories').doc('c').set({'name': 'Moradia'});
    await user.collection('transactions').doc('t').set({
      'type': 'expense',
      'amount': 900,
      'date': Timestamp(1000, 7000),
      'taxa': 0.8,
      'tags': [
        'x',
        {'em': Timestamp(1, 0)},
      ],
    });
    final card = user.collection('credit_cards').doc('k');
    await card.set({'name': 'Cartão'});
    await card.collection('invoices').doc('2026-12').set({'totalCents': 5});
  });

  test('ler o arquivo devolve exatamente os mesmos dados', () async {
    final file = await service.create();
    final read = BackupFile.parse(file.toBytes());
    expect(read.snapshot.checksum, file.snapshot.checksum);
    expect(read.snapshot.diff(file.snapshot).isEmpty, isTrue);
    expect(read.snapshot.counts['invoices'], 1);
    expect(read.snapshot.totalBalance, 12345);
    expect(read.snapshot.document('transactions/t'),
        (await user.collection('transactions').doc('t').get()).data());
  });

  test('restaurar desfaz edição, exclusão e inclusão', () async {
    final file = BackupFile.parse((await service.create()).toBytes());
    await user.collection('accounts').doc('a').update({'balance': 1});
    await user.collection('transactions').doc('t').delete();
    await user.collection('transactions').doc('novo').set({'amount': 1});
    await user.collection('subcategories').doc('c_x').set({'name': 'X'});
    await user
        .collection('credit_cards')
        .doc('k')
        .collection('invoices')
        .doc('2026-12')
        .delete();

    final after = await service.restore(file);
    expect(after.checksum, file.snapshot.checksum);
    final again = await service.restore(file);
    expect(again.checksum, file.snapshot.checksum);
  });

  test('preferências voltam, inclusive as que estavam no padrão', () async {
    final file = BackupFile.parse((await service.create()).toBytes());
    expect(service.samePreferences(file), isTrue);
    await service.preferences.setInt('month_start_day', 1);
    await service.preferences.setString('theme_mode', 'light');
    expect(service.samePreferences(file), isFalse);

    await service.restore(file);
    expect(service.preferences.getInt('month_start_day'), 25);
    expect(service.preferences.get('theme_mode'), isNull);
    expect(service.samePreferences(file), isTrue);
  });

  test('recusa arquivo alterado, estranho ou de outra conta', () async {
    final file = await service.create();
    final text = utf8.decode(file.toBytes());
    final json = jsonDecode(text) as Map<String, dynamic>;
    ((json['data'] as Map)['accounts/a'] as Map)['balance'] = 99999;
    for (final bytes in [
      utf8.encode(jsonEncode(json)),
      utf8.encode('{"a":1}'),
      utf8.encode(text.substring(0, text.length ~/ 2)),
    ]) {
      expect(() => BackupFile.parse(bytes), throwsFormatException);
    }

    final other = BackupFile(
      userId: 'outro',
      createdAt: file.createdAt,
      appVersion: file.appVersion,
      snapshot: DataSnapshot({}),
      preferences: const {},
    );
    await expectLater(
        service.restore(other), throwsA(isA<ValidationException>()));
    expect((await service.readAll()).checksum, file.snapshot.checksum);
  });
}
