// lib/features/backup/domain/data_snapshot.dart

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:crypto/crypto.dart';

/// Nome de cada coleção na tela.
const Map<String, String> kCollectionLabels = {
  'accounts': 'Contas bancárias',
  'transactions': 'Lançamentos',
  'categories': 'Categorias',
  'subcategories': 'Subcategorias',
  'fixed_bills': 'Contas fixas',
  'credit_cards': 'Cartões de crédito',
  'invoices': 'Faturas pagas',
  'budgets': 'Orçamentos',
  'goals': 'Metas',
  'settings': 'Configurações',
};

/// Retrato de tudo o que o usuário tem no servidor num momento.
///
/// Cada documento é guardado pelo caminho dentro de `users/{uid}`, como
/// `transactions/abc`; o próprio documento do usuário tem o caminho vazio.
final class DataSnapshot {
  DataSnapshot(Map<String, Map<String, dynamic>> docs)
      : _encoded = {
          for (final path in docs.keys.toList()..sort())
            path: encodeValue(docs[path]) as Map<String, dynamic>,
        };

  DataSnapshot._(this._encoded);

  /// Lê o que [toJson] gerou.
  factory DataSnapshot.fromJson(Map<String, dynamic> json) => DataSnapshot._({
        for (final path in json.keys.toList()..sort())
          path: Map<String, dynamic>.from(json[path] as Map),
      });

  final Map<String, Map<String, dynamic>> _encoded;

  Map<String, dynamic> toJson() => _encoded;

  Iterable<String> get paths => _encoded.keys;

  /// Documento de [path] pronto para gravar no Firestore.
  Map<String, dynamic> document(String path) =>
      decodeValue(_encoded[path]) as Map<String, dynamic>;

  /// Coleção de um caminho: `credit_cards/x/invoices/y` é `invoices`.
  static String collectionOf(String path) {
    final parts = path.split('/');
    return parts.length < 2 ? '' : parts[parts.length - 2];
  }

  /// Identifica o conteúdo: dados iguais têm sempre o mesmo código.
  late final String checksum =
      sha256.convert(utf8.encode(jsonEncode(_encoded))).toString();

  late final Map<String, int> counts = () {
    final result = {for (final name in kCollectionLabels.keys) name: 0};
    for (final path in paths) {
      final name = collectionOf(path);
      if (name.isNotEmpty) result[name] = (result[name] ?? 0) + 1;
    }
    return result;
  }();

  /// Saldo de cada conta bancária, em centavos, por id.
  late final Map<String, ({String name, int balance})> balances = {
    for (final MapEntry(:key, :value) in _encoded.entries)
      if (collectionOf(key) == 'accounts')
        key.split('/').last: (
          name: value['name'] as String? ?? '',
          balance: (value['balance'] as num?)?.toInt() ?? 0,
        ),
  };

  int get totalBalance =>
      balances.values.fold(0, (total, a) => total + a.balance);

  /// Soma dos lançamentos de [type], de qualquer situação, em centavos.
  int transactionTotal(String type) => _encoded.entries
      .where((e) =>
          collectionOf(e.key) == 'transactions' && e.value['type'] == type)
      .fold(0, (total, e) => total + (e.value['amount'] as num).toInt());

  /// O que mudou deste retrato para [after], fora as coleções [ignore].
  SnapshotDiff diff(DataSnapshot after, {Set<String> ignore = const {}}) {
    bool counts(String path) => !ignore.contains(collectionOf(path));
    final added = <String>[], changed = <String>[], removed = <String>[];
    for (final path in after.paths.where(counts)) {
      final old = _encoded[path];
      if (old == null) {
        added.add(path);
      } else if (jsonEncode(old) != jsonEncode(after._encoded[path])) {
        changed.add(path);
      }
    }
    for (final path in paths.where(counts)) {
      if (!after._encoded.containsKey(path)) removed.add(path);
    }
    return (added: added, changed: changed, removed: removed);
  }

  /// Valor do Firestore como JSON, com chaves em ordem.
  ///
  /// Falha com um tipo desconhecido em vez de gravar um backup incompleto.
  static Object? encodeValue(Object? value) => switch (value) {
        null || bool() || String() || int() => value,
        // 1.0 e 1 são o mesmo valor, e na web não há diferença entre eles.
        double() when value.isFinite && value == value.truncateToDouble() =>
          value.toInt(),
        double() when value.isFinite => value,
        Timestamp() => {
            _timestampKey: [value.seconds, value.nanoseconds],
          },
        List() => [for (final v in value) encodeValue(v)],
        Map() => <String, dynamic>{
            for (final key in value.keys.cast<String>().toList()..sort())
              key: encodeValue(value[key]),
          },
        _ => throw UnsupportedError('Tipo sem suporte: ${value.runtimeType}'),
      };

  static Object? decodeValue(Object? value) => switch (value) {
        {_timestampKey: [final int seconds, final int nanoseconds]}
            when value.length == 1 =>
          Timestamp(seconds, nanoseconds),
        Map() => <String, dynamic>{
            for (final MapEntry(:key, value: v) in value.entries)
              key as String: decodeValue(v),
          },
        List() => [for (final v in value) decodeValue(v)],
        _ => value,
      };

  static const _timestampKey = '@timestamp';
}

/// Caminhos dos documentos criados, alterados e removidos.
typedef SnapshotDiff = ({
  List<String> added,
  List<String> changed,
  List<String> removed,
});

extension SnapshotDiffX on SnapshotDiff {
  bool get isEmpty => added.isEmpty && changed.isEmpty && removed.isEmpty;
}
