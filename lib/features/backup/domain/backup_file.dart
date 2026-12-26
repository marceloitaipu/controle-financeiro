// lib/features/backup/domain/backup_file.dart

import 'dart:convert';
import 'dart:typed_data';

import 'data_snapshot.dart';

/// Arquivo de backup: os dados, as preferências do aparelho e um código que
/// confere se nada se perdeu.
final class BackupFile {
  const BackupFile({
    required this.userId,
    required this.createdAt,
    required this.appVersion,
    required this.snapshot,
    required this.preferences,
  });

  static const _format = 'controle-financeiro-backup';
  static const _formatVersion = 1;

  final String userId;
  final DateTime createdAt;
  final String appVersion;
  final DataSnapshot snapshot;

  /// Tema, início do mês e outras escolhas guardadas só no aparelho.
  final Map<String, Object> preferences;

  /// Começo do código de conferência, para identificar o arquivo.
  String get code => snapshot.checksum.substring(0, 8);

  String get fileName {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = createdAt;
    return 'controle-financeiro-backup_${d.year}-${two(d.month)}-${two(d.day)}'
        '_${two(d.hour)}h${two(d.minute)}_$code.json';
  }

  Uint8List toBytes() => utf8.encode(jsonEncode({
        'format': _format,
        'formatVersion': _formatVersion,
        'createdAt': createdAt.toIso8601String(),
        'appVersion': appVersion,
        'userId': userId,
        'checksum': snapshot.checksum,
        'counts': snapshot.counts,
        'balances': {
          for (final MapEntry(:key, :value) in snapshot.balances.entries)
            key: value.balance,
        },
        'preferences': preferences,
        'data': snapshot.toJson(),
      }));

  /// Lê e confere um arquivo. Lança [FormatException] com o motivo quando ele
  /// não é um backup deste app ou foi alterado.
  factory BackupFile.parse(List<int> bytes) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      throw const FormatException('Este arquivo não é um backup do app.');
    }
    if (json is! Map<String, dynamic> || json['format'] != _format) {
      throw const FormatException('Este arquivo não é um backup do app.');
    }
    if (json['formatVersion'] != _formatVersion) {
      throw const FormatException(
        'Este backup é de uma versão mais nova do app.',
      );
    }
    final BackupFile file;
    try {
      file = BackupFile(
        userId: json['userId'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        appVersion: json['appVersion'] as String,
        snapshot: DataSnapshot.fromJson(json['data'] as Map<String, dynamic>),
        preferences: (json['preferences'] as Map).cast<String, Object>(),
      );
    } catch (_) {
      throw const FormatException('O backup está incompleto.');
    }
    if (file.snapshot.checksum != json['checksum']) {
      throw const FormatException(
        'O backup foi alterado ou está danificado: o código não confere.',
      );
    }
    return file;
  }
}
