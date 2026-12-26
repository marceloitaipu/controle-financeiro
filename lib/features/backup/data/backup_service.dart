// lib/features/backup/data/backup_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/firestore_helper.dart';
import '../domain/backup_file.dart';
import '../domain/data_snapshot.dart';

/// Backup e restauração de todos os dados do usuário.
class BackupService {
  BackupService(this.firestore, this.userId, this.preferences);

  final FirebaseFirestore firestore;
  final String userId;
  final SharedPreferences preferences;

  static const _collections = [
    'accounts',
    'transactions',
    'categories',
    'subcategories',
    'fixed_bills',
    'credit_cards',
    'budgets',
    'goals',
    'settings',
  ];

  /// Ordem de gravação ao restaurar: uma subcategoria só entra depois da
  /// categoria dela. A exclusão segue a ordem inversa.
  static const _restoreOrder = [
    '',
    'categories',
    'subcategories',
    'accounts',
    'credit_cards',
    'invoices',
    'goals',
    'budgets',
    'fixed_bills',
    'transactions',
    'settings',
  ];

  static const _preferenceKeys = [
    AppConstants.kThemeModeKey,
    AppConstants.kMonthStartDayKey,
    AppConstants.kCurrencyKey,
    AppConstants.kNotifDailyReminder,
    AppConstants.kNotifDailyHour,
    AppConstants.kNotifDailyMinute,
    AppConstants.kNotifBudgetAlerts,
    AppConstants.kNotifGoalReminders,
    AppConstants.kNotifWeeklyReport,
    AppConstants.kNotifBillReminders,
  ];

  DocumentReference<Map<String, dynamic>> get _user =>
      firestore.collection('users').doc(userId);

  DocumentReference<Map<String, dynamic>> _ref(String path) =>
      path.isEmpty ? _user : firestore.doc('${_user.path}/$path');

  /// Lê tudo direto do servidor, depois de enviar o que estava na fila deste
  /// aparelho. Falha sem conexão, em vez de devolver dados incompletos.
  Future<DataSnapshot> readAll() async {
    await onServer(firestore.waitForPendingWrites);
    const server = GetOptions(source: Source.server);
    final docs = <String, Map<String, dynamic>>{};

    final root = await onServer(() => _user.get(server));
    if (root.exists) docs[''] = root.data()!;

    Future<void> read(String path) async {
      final snap = await onServer(() => _user.collection(path).get(server));
      for (final d in snap.docs) {
        docs['$path/${d.id}'] = d.data();
      }
    }

    for (final name in _collections) {
      try {
        await read(name);
      } on FirebaseException catch (e) {
        // Antes de publicar as regras novas não existe nenhuma subcategoria,
        // e o servidor recusa até a leitura.
        if (name == 'subcategories' && e.code == 'permission-denied') continue;
        rethrow;
      }
    }
    for (final path in docs.keys
        .where((p) => DataSnapshot.collectionOf(p) == 'credit_cards')
        .toList()) {
      await read('$path/invoices');
    }
    return DataSnapshot(docs);
  }

  Future<BackupFile> create() async => BackupFile(
        userId: userId,
        createdAt: DateTime.now(),
        appVersion: AppConstants.appVersion,
        snapshot: await readAll(),
        preferences: _currentPreferences,
      );

  Map<String, Object> get _currentPreferences => {
        for (final key in _preferenceKeys)
          if (preferences.get(key) case final value?) key: value,
      };

  /// Se as escolhas deste aparelho são as mesmas de [file].
  bool samePreferences(BackupFile file) =>
      mapEquals(_currentPreferences, file.preferences);

  /// Deixa os dados do servidor exatamente como em [file]: recria o que foi
  /// apagado, desfaz o que mudou e remove o que é mais novo que o backup.
  ///
  /// Se parar no meio, chamar de novo termina. Retorna os dados já relidos
  /// do servidor, para conferir com o backup.
  Future<DataSnapshot> restore(BackupFile file) async {
    if (file.userId != userId) {
      throw const ValidationException('Este backup é de outra conta.');
    }
    final target = file.snapshot;
    final diff = (await readAll()).diff(target);
    final writes = [...diff.added, ...diff.changed];

    for (final name in _restoreOrder) {
      await _commit(
        writes.where((p) => DataSnapshot.collectionOf(p) == name),
        (batch, path) => batch.set(_ref(path), target.document(path)),
        // Cada subcategoria nova faz as regras consultarem a categoria dela,
        // e o Firestore limita as consultas por lote.
        size: name == 'subcategories' ? 10 : 300,
      );
    }
    for (final name in _restoreOrder.reversed) {
      if (name.isEmpty) continue; // O perfil nunca é apagado.
      await _commit(
        diff.removed.where((p) => DataSnapshot.collectionOf(p) == name),
        (batch, path) => batch.delete(_ref(path)),
      );
    }

    for (final key in _preferenceKeys) {
      switch (file.preferences[key]) {
        // Ausente no backup: estava no padrão.
        case null:
          await preferences.remove(key);
        case final bool v:
          await preferences.setBool(key, v);
        case final int v:
          await preferences.setInt(key, v);
        case final String v:
          await preferences.setString(key, v);
      }
    }
    return readAll();
  }

  Future<void> _commit(
    Iterable<String> paths,
    void Function(WriteBatch batch, String path) add, {
    int size = 300,
  }) async {
    final list = paths.toList();
    for (var i = 0; i < list.length; i += size) {
      final batch = firestore.batch();
      for (final path in list.skip(i).take(size)) {
        add(batch, path);
      }
      await onServer(batch.commit);
    }
  }
}
