// lib/features/categories/data/category_usage.dart

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/firestore_helper.dart';

const _labels = {
  'transactions': 'lançamentos',
  'budgets': 'orçamentos',
  'fixed_bills': 'contas fixas',
  'subcategories': 'subcategorias',
};

/// Lança [ConflictException] se algum documento de [inCollections] aponta
/// para [id] em [field].
///
/// Consulta o servidor: sem conexão não dá para saber, e a exclusão falha.
Future<void> ensureUnused(
  DocumentReference<Map<String, dynamic>> user, {
  required String field,
  required String id,
  required List<String> inCollections,
}) async {
  for (final name in inCollections) {
    final found = await onServer(() => user
        .collection(name)
        .where(field, isEqualTo: id)
        .limit(1)
        .get(const GetOptions(source: Source.server)));
    if (found.docs.isNotEmpty) {
      throw ConflictException(
        'Não dá para excluir: há ${_labels[name]} com ela. '
        'Arquive para tirar dos novos lançamentos.',
      );
    }
  }
}
