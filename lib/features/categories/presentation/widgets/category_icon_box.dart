// lib/features/categories/presentation/widgets/category_icon_box.dart

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';

/// Ícone de categoria ou subcategoria sobre um fundo claro da mesma cor.
class CategoryIconBox extends StatelessWidget {
  const CategoryIconBox({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
  });

  final IconData icon;

  /// Cor gravada; é ajustada para ser legível no tema atual.
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final readable = context.palette.readable(color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: readable.withValues(alpha: 0.15),
        borderRadius: AppRadius.inputRadius,
      ),
      child: Icon(icon, color: readable, size: size * 0.55),
    );
  }
}
