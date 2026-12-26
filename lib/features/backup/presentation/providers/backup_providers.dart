// lib/features/backup/presentation/providers/backup_providers.dart

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/firebase_providers.dart';
import '../../../../shared/providers/shared_preferences_provider.dart';
import '../../data/backup_service.dart';
import '../../domain/backup_file.dart';

part 'backup_providers.g.dart';

@Riverpod(keepAlive: true)
BackupService backupService(Ref ref) => BackupService(
      ref.watch(firebaseFirestoreProvider),
      ref.watch(currentUserIdProvider),
      ref.watch(sharedPreferencesProvider),
    );

/// Grava [file] onde a pessoa escolher. Retorna false se ela desistir.
///
/// Relê os bytes antes de oferecer o arquivo, para nunca entregar um backup
/// que não possa ser restaurado.
Future<bool> saveBackupFile(BackupFile file) async {
  final bytes = file.toBytes();
  BackupFile.parse(bytes);
  final saved = await FilePicker.saveFile(
    fileName: file.fileName,
    bytes: bytes,
    mimeType: 'application/json',
  );
  // Na web o navegador baixa o arquivo direto, sem dizer onde.
  return kIsWeb || saved != null;
}
