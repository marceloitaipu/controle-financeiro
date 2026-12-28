// lib/features/transactions/presentation/widgets/category_picker_sheet.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/entities/subcategory.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../categories/presentation/widgets/subcategory_error.dart';

/// Categoria escolhida, com a subcategoria se houver.
typedef CategorySelection = ({Category category, Subcategory? subcategory});

/// Exibe um bottom sheet em grade para selecionar uma categoria e, se ela
/// tiver subcategorias, uma delas ou "Sem subcategoria".
///
/// Arquivadas não aparecem, a não ser a que já está selecionada.
/// Retorna null se cancelado.
Future<CategorySelection?> showCategoryPicker({
  required BuildContext context,
  required WidgetRef ref,
  required CategoryType type,
  String? selectedId,
  String? selectedSubcategoryId,
}) {
  return showModalBottomSheet<CategorySelection>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CategoryPickerSheet(
      type: type,
      selectedId: selectedId,
      selectedSubcategoryId: selectedSubcategoryId,
    ),
  );
}

class _CategoryPickerSheet extends ConsumerStatefulWidget {
  const _CategoryPickerSheet({
    required this.type,
    this.selectedId,
    this.selectedSubcategoryId,
  });

  final CategoryType type;
  final String? selectedId;
  final String? selectedSubcategoryId;

  @override
  ConsumerState<_CategoryPickerSheet> createState() =>
      _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<_CategoryPickerSheet> {
  /// Categoria já escolhida, enquanto a pessoa escolhe a subcategoria.
  Category? _category;

  List<Subcategory> _optionsOf(Category category) => [
        for (final s in ref.read(categoryLookupProvider).of(category.id))
          if (!s.isArchived || s.id == widget.selectedSubcategoryId) s,
      ];

  void _pickCategory(Category category) {
    if (_optionsOf(category).isEmpty) {
      _finish(category, null);
    } else {
      setState(() => _category = category);
    }
  }

  void _finish(Category category, Subcategory? subcategory) =>
      Navigator.of(context)
          .pop((category: category, subcategory: subcategory));

  Widget _grid(ScrollController controller, List<Widget> children) =>
      GridView.count(
        controller: controller,
        padding: const EdgeInsets.all(AppSpacing.lg),
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        children: children,
      );

  Widget _subcategoryGrid(ScrollController controller, Category category) {
    final isCurrent = category.id == widget.selectedId;
    return _grid(controller, [
      _CategoryGridItem(
        name: 'Sem subcategoria',
        icon: Icons.block_rounded,
        color: AppColors.categoryOther,
        isSelected: isCurrent && widget.selectedSubcategoryId == null,
        onTap: () => _finish(category, null),
      ),
      for (final s in _optionsOf(category))
        _CategoryGridItem(
          name: s.name,
          icon: s.icon,
          color: s.colorIn(category),
          isSelected: s.id == widget.selectedSubcategoryId,
          onTap: () => _finish(category, s),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(watchCategoriesProvider(widget.type));
    // Mantém as subcategorias carregadas enquanto a folha está aberta.
    ref.watch(categoryLookupProvider);
    final subcategories = ref.watch(watchSubcategoriesProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final category = _category;

    final title = category?.name ??
        (widget.type == CategoryType.income
            ? 'Categoria de receita'
            : 'Categoria de despesa');

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      expand: false,
      builder: (_, scrollController) => Container(
        decoration: BoxDecoration(
          color: context.palette.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // ── Handle ──────────────────────────────────────────────────────
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Title ────────────────────────────────────────────────────────
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xl2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (category != null)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      tooltip: 'Trocar categoria',
                      onPressed: () => setState(() => _category = null),
                    ),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Sem as subcategorias dá para lançar, mas a etapa delas não abre.
            if (subcategories.hasError)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: Text(
                  subcategoryErrorText(subcategories.error),
                  style: TextStyle(color: colorScheme.error),
                ),
              ),

            // ── Grid de categorias ───────────────────────────────────────────
            Expanded(
              child: category != null
                  ? _subcategoryGrid(scrollController, category)
                  : categoriesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const SizedBox.shrink(),
                data: (all) {
                  final categories = [
                    for (final c in all)
                      if (!c.isArchived || c.id == widget.selectedId) c,
                  ];
                  if (categories.isEmpty) {
                    return Center(
                      child: Text(
                        'Nenhuma categoria disponível.',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    );
                  }

                  return _grid(scrollController, [
                    for (final c in categories)
                      _CategoryGridItem(
                        name: c.name,
                        icon: c.icon,
                        color: c.color,
                        isSelected: c.id == widget.selectedId,
                        onTap: () => _pickCategory(c),
                      ),
                  ]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGridItem extends StatelessWidget {
  const _CategoryGridItem({
    required this.name,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.readable(this.color);
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.15)
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: AppRadius.cardRadius,
          border: Border.all(
            color: isSelected
                ? color
                : colorScheme.outlineVariant.withValues(alpha: 0.4),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 28,
            ),
            const SizedBox(height: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected
                      ? color
                      : colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
