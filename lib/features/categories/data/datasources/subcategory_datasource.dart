// lib/features/categories/data/datasources/subcategory_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/firestore_helper.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/subcategory.dart';
import '../category_usage.dart';
import '../models/subcategory_model.dart';

/// Acesso ao Firestore para subcategorias (`users/{uid}/subcategories`).
class SubcategoryDataSource {
  SubcategoryDataSource(this.firestore, this.userId);

  final FirebaseFirestore firestore;
  final String userId;

  DocumentReference<Map<String, dynamic>> get _user =>
      firestore.collection('users').doc(userId);

  CollectionReference<Map<String, dynamic>> get _col =>
      _user.collection('subcategories');

  Stream<List<Subcategory>> watchAll() => _col.snapshots().map(
        (s) => s.docs.map(SubcategoryModel.fromFirestore).toList()
          ..sort((a, b) => compareByOrder(
                (a.sortOrder, a.name),
                (b.sortOrder, b.name),
              )),
      );

  /// Cria (id vazio) ou atualiza.
  Future<void> save(Subcategory sub) {
    if (sub.id.isEmpty) {
      final id = Subcategory.idFor(sub.categoryId, const Uuid().v4());
      return confirmOrQueue(
        _col.doc(id).set(SubcategoryModel.toFirestore(sub)),
      );
    }
    return confirmOrQueue(_col.doc(sub.id).update(clearMissing(
          SubcategoryModel.toFirestore(sub),
          SubcategoryModel.optionalFields,
        )));
  }

  /// Arquiva ou reativa. Os lançamentos da subcategoria não mudam.
  Future<void> setArchived(String id, bool archived) =>
      confirmOrQueue(_col.doc(id).update({
        'isArchived': archived,
        'updatedAt': FieldValue.serverTimestamp(),
      }));

  /// Grava a ordem de exibição.
  Future<void> reorder(List<String> ids) {
    final batch = firestore.batch();
    for (final (i, id) in ids.indexed) {
      batch.update(_col.doc(id), {'sortOrder': i});
    }
    return confirmOrQueue(batch.commit());
  }

  /// Exclui a subcategoria. Lança `ConflictException` se algo a usa.
  Future<void> delete(String id) async {
    await ensureUnused(
      _user,
      field: 'subcategoryId',
      id: id,
      inCollections: const ['transactions', 'budgets', 'fixed_bills'],
    );
    await confirmOrQueue(_col.doc(id).delete());
  }
}
