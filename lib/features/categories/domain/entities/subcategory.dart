// lib/features/categories/domain/entities/subcategory.dart

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/icon_registry.dart';
import 'category.dart';

/// Subcategoria de uma [Category], como "Aluguel" em "Moradia".
///
/// O [id] começa com o id da categoria principal ([idFor]). Assim, um
/// lançamento com subcategoria de outra categoria é reconhecido só pelos dois
/// ids, no app e nas regras do Firestore, sem consultar nada.
final class Subcategory extends Equatable {
  const Subcategory({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.name,
    required this.iconCodePoint,
    this.iconFontFamily = 'MaterialIcons',
    this.colorHex,
    this.isArchived = false,
    this.sortOrder,
    required this.createdAt,
    this.updatedAt,
  });

  /// Valor de filtro para "lançamentos sem subcategoria". Nunca é gravado.
  static const String none = '_none';

  final String id;
  final String userId;

  /// Categoria principal. Não muda depois de criada.
  final String categoryId;
  final String name;
  final int iconCodePoint;
  final String iconFontFamily;

  /// Cor própria (ex.: '#EF5350'). Nula: usa a da categoria principal.
  final String? colorHex;

  /// Arquivada: fica no histórico, mas não aparece em novos lançamentos.
  final bool isArchived;

  /// Posição na lista. Nula: depois das ordenadas, por nome.
  final int? sortOrder;
  final DateTime createdAt;
  final DateTime? updatedAt;

  IconData get icon => IconRegistry.fromCodePoint(iconCodePoint);

  /// Cor própria ou a da categoria principal, [parent].
  String colorHexIn(Category? parent) =>
      colorHex ?? parent?.colorHex ?? '#78909C';

  Color colorIn(Category? parent) => parseHexColor(colorHexIn(parent));

  /// Id de uma subcategoria de [categoryId]; [key] é o trecho que a distingue.
  static String idFor(String categoryId, String key) => '${categoryId}_$key';

  /// [subcategoryId] se for de [categoryId]; senão, nulo.
  static String? checked(String? subcategoryId, String? categoryId) =>
      subcategoryId != null &&
              categoryId != null &&
              subcategoryId.startsWith('${categoryId}_')
          ? subcategoryId
          : null;

  Subcategory copyWith({
    String? id,
    String? name,
    bool? isArchived,
    int? sortOrder,
  }) =>
      Subcategory(
        id: id ?? this.id,
        userId: userId,
        categoryId: categoryId,
        name: name ?? this.name,
        iconCodePoint: iconCodePoint,
        iconFontFamily: iconFontFamily,
        colorHex: colorHex,
        isArchived: isArchived ?? this.isArchived,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  @override
  List<Object?> get props => [
        id,
        userId,
        categoryId,
        name,
        iconCodePoint,
        iconFontFamily,
        colorHex,
        isArchived,
        sortOrder,
        createdAt,
        updatedAt,
      ];
}

/// Busca de categorias e subcategorias por id.
final class CategoryLookup {
  CategoryLookup(this.categories, this.subcategories)
      : _categories = {for (final c in categories) c.id: c},
        _subcategories = {for (final s in subcategories) s.id: s};

  final List<Category> categories;
  final List<Subcategory> subcategories;
  final Map<String, Category> _categories;
  final Map<String, Subcategory> _subcategories;

  Category? category(String? id) => _categories[id];
  Subcategory? subcategory(String? id) => _subcategories[id];

  /// Subcategorias de [categoryId], em ordem, arquivadas ou não.
  List<Subcategory> of(String? categoryId) => [
        for (final s in subcategories)
          if (s.categoryId == categoryId) s
      ];

  /// "Moradia › Aluguel", só "Moradia", ou nulo se a categoria não existe.
  String? label(String? categoryId, String? subcategoryId) {
    final category = _categories[categoryId];
    if (category == null) return null;
    final sub = _subcategories[subcategoryId];
    return sub == null ? category.name : '${category.name} › ${sub.name}';
  }
}
