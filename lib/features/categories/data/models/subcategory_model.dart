// lib/features/categories/data/models/subcategory_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/theme/icon_registry.dart';
import '../../domain/entities/subcategory.dart';

/// Conversão de [Subcategory] de e para o Firestore
/// (`users/{uid}/subcategories`).
abstract final class SubcategoryModel {
  /// Campos que [toFirestore] omite quando estão vazios.
  static const optionalFields = ['colorHex', 'sortOrder'];

  static Subcategory fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return Subcategory(
      id: doc.id,
      userId: d['userId'] as String,
      categoryId: d['categoryId'] as String,
      name: d['name'] as String,
      iconCodePoint:
          d['iconCodePoint'] as int? ?? IconRegistry.fallback.codePoint,
      iconFontFamily: d['iconFontFamily'] as String? ?? 'MaterialIcons',
      colorHex: d['colorHex'] as String?,
      isArchived: d['isArchived'] as bool? ?? false,
      sortOrder: (d['sortOrder'] as num?)?.toInt(),
      // Nulo até o servidor confirmar a gravação.
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Subcategory s) => {
        'userId': s.userId,
        'categoryId': s.categoryId,
        'name': s.name,
        'iconCodePoint': s.iconCodePoint,
        'iconFontFamily': s.iconFontFamily,
        if (s.colorHex != null) 'colorHex': s.colorHex,
        'isArchived': s.isArchived,
        if (s.sortOrder != null) 'sortOrder': s.sortOrder,
        'createdAt': Timestamp.fromDate(s.createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
