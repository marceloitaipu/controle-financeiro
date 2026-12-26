// lib/features/reports/presentation/widgets/category_rank_list.dart

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../categories/domain/entities/category.dart';
import '../providers/report_providers.dart';
import '../../../../core/theme/icon_registry.dart';

/// Despesas da maior para a menor, com barra de progresso. Tocar numa
/// categoria com subcategorias mostra a divisão; nas demais, chama [onOpen].
class CategoryRankList extends StatelessWidget {
  const CategoryRankList({super.key, required this.data, required this.onOpen});

  final List<CategoryExpense> data;

  /// Ver os lançamentos do item.
  final void Function(CategoryExpense item) onOpen;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: Text('Sem despesas no período.')),
      );
    }

    return Column(
      children: [
        for (final item in data)
          item.children.isEmpty
              ? _CategoryRow(
                  key: ValueKey('${item.categoryId}|${item.subcategoryId}'),
                  item: item,
                  onTap: () => onOpen(item),
                )
              : _ExpandableRow(
                  key: ValueKey(item.categoryId),
                  item: item,
                  onOpen: onOpen,
                ),
      ],
    );
  }
}

class _ExpandableRow extends StatefulWidget {
  const _ExpandableRow({super.key, required this.item, required this.onOpen});

  final CategoryExpense item;
  final void Function(CategoryExpense item) onOpen;

  @override
  State<_ExpandableRow> createState() => _ExpandableRowState();
}

class _ExpandableRowState extends State<_ExpandableRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CategoryRow(
          item: item,
          expanded: _expanded,
          onTap: () => setState(() => _expanded = !_expanded),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final child in item.children)
                  _CategoryRow(item: child, onTap: () => widget.onOpen(child)),
                TextButton.icon(
                  onPressed: () => widget.onOpen(item),
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: Text(
                    'Ver os ${item.transactionCount} lançamentos de '
                    '${item.categoryName}',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.item,
    required this.onTap,
    this.expanded,
  });

  final CategoryExpense item;
  final VoidCallback onTap;

  /// Nulo quando não há o que expandir.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = context.palette.readable(parseHexColor(item.colorHex));

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.inputRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            // Ícone
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: AppRadius.inputRadius,
              ),
              child: Icon(
                IconRegistry.fromCodePoint(item.iconCodePoint),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Nome + barra
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.categoryName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(item.total),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadius.fullRadius,
                          child: LinearProgressIndicator(
                            value: item.percentage,
                            minHeight: 5,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${(item.percentage * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              switch (expanded) {
                null => Icons.chevron_right_rounded,
                true => Icons.expand_less_rounded,
                false => Icons.expand_more_rounded,
              },
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
