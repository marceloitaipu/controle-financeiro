// lib/features/categories/domain/entities/category.dart

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/icon_registry.dart';

/// Tipo da categoria.
enum CategoryType { income, expense }

/// Cor a partir do texto gravado, ex.: '#EF5350'.
Color parseHexColor(String hex) =>
    Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

/// Ordem de exibição: primeiro as ordenadas à mão, depois as outras por nome.
int compareByOrder(
  (int? order, String name) a,
  (int? order, String name) b,
) {
  final (orderA, nameA) = a;
  final (orderB, nameB) = b;
  if (orderA != orderB) {
    if (orderA == null) return 1;
    if (orderB == null) return -1;
    return orderA.compareTo(orderB);
  }
  return nameA.compareTo(nameB);
}

/// Entidade imutável de domínio para categorias de transação.
final class Category extends Equatable {
  const Category({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.colorHex,
    required this.iconCodePoint,
    required this.iconFontFamily,
    this.isDefault = false,
    this.isArchived = false,
    this.sortOrder,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final CategoryType type;

  /// Cor como string hex, ex: '#EF5350'
  final String colorHex;

  /// [IconData.codePoint] do ícone
  final int iconCodePoint;

  /// [IconData.fontFamily] do ícone
  final String iconFontFamily;

  /// Categoria criada pelo seed padrão
  final bool isDefault;

  /// Arquivada: fica no histórico, mas não aparece em novos lançamentos.
  final bool isArchived;

  /// Posição na lista. Nula: depois das ordenadas, por nome.
  final int? sortOrder;

  final DateTime createdAt;
  final DateTime? updatedAt;

  Color get color => parseHexColor(colorHex);

  IconData get icon => IconRegistry.fromCodePoint(iconCodePoint);

  Category copyWith({
    String? id,
    String? userId,
    String? name,
    CategoryType? type,
    String? colorHex,
    int? iconCodePoint,
    String? iconFontFamily,
    bool? isDefault,
    bool? isArchived,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      colorHex: colorHex ?? this.colorHex,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      isDefault: isDefault ?? this.isDefault,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        type,
        colorHex,
        iconCodePoint,
        iconFontFamily,
        isDefault,
        isArchived,
        sortOrder,
        createdAt,
        updatedAt,
      ];
}
