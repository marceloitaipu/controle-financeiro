// lib/features/reports/presentation/pages/reports_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/entities/subcategory.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../providers/report_providers.dart';
import '../widgets/category_rank_list.dart';
import '../widgets/report_bar_chart.dart';
import '../widgets/report_line_chart.dart';
import '../widgets/report_pie_chart.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(reportFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        actions: [
          if (filter.period != ReportPeriod.thisMonth ||
              filter.categoryId != null ||
              filter.accountId != null)
            TextButton(
              onPressed: () => ref.read(reportFilterProvider.notifier).reset(),
              child: const Text('Limpar'),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Seletor de período ────────────────────────────────────────
          _PeriodSelector(filter: filter),
          const SizedBox(height: AppSpacing.sm),
          _CategoryFilter(filter: filter),
          // ── Conteúdo ──────────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: AppSpacing.pagePadding,
              children: const [
                _SummarySection(),
                SizedBox(height: AppSpacing.xl),
                _EvolutionSection(),
                SizedBox(height: AppSpacing.xl),
                _CategorySection(),
                SizedBox(height: AppSpacing.xl),
                _TopSubcategoriesSection(),
                _ComparisonSection(),
                SizedBox(height: AppSpacing.xl),
                _BalanceSection(),
                SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Seletor de período ────────────────────────────────────────────────────────

class _PeriodSelector extends ConsumerWidget {
  const _PeriodSelector({required this.filter});
  final ReportFilterState filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        children: ReportPeriod.values.map((period) {
          final selected = filter.period == period;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilterChip(
              label: Text(period.label),
              selected: selected,
              onSelected: (_) {
                if (period == ReportPeriod.custom) {
                  _pickCustomRange(context, ref);
                } else {
                  ref.read(reportFilterProvider.notifier).setPeriod(period);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _pickCustomRange(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: DateTime(now.year, now.month),
        end: now,
      ),
    );
    if (range != null) {
      ref.read(reportFilterProvider.notifier).setCustomRange(
            range.start,
            range.end,
          );
    }
  }
}

// ── Filtro de categoria e subcategoria ────────────────────────────────────────

class _CategoryFilter extends ConsumerWidget {
  const _CategoryFilter({required this.filter});
  final ReportFilterState filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookup = ref.watch(categoryLookupProvider);
    final notifier = ref.read(reportFilterProvider.notifier);
    final categoryId = filter.categoryId;
    final subcategories = lookup.of(categoryId);

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        children: [
          _FilterMenu(
            allLabel: 'Todas as categorias',
            selected: categoryId,
            options: {
              for (final c in lookup.categories)
                if (c.type != CategoryType.income) c.id: c.name,
            },
            onSelected: notifier.setCategory,
          ),
          if (categoryId != null && subcategories.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            _FilterMenu(
              allLabel: 'Todas as subcategorias',
              selected: filter.subcategoryId,
              options: {
                for (final s in subcategories) s.id: s.name,
                Subcategory.none: 'Sem subcategoria',
              },
              onSelected: (id) => notifier.setCategory(categoryId, id),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({
    required this.allLabel,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String allLabel;
  final String? selected;

  /// Id → nome.
  final Map<String, String> options;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          onPressed: () => onSelected(null),
          child: Text(allLabel),
        ),
        for (final MapEntry(key: id, value: name) in options.entries)
          MenuItemButton(
            onPressed: () => onSelected(id),
            child: Text(name),
          ),
      ],
      builder: (context, controller, _) => FilterChip(
        avatar: const Icon(Icons.arrow_drop_down_rounded),
        label: Text(options[selected] ?? allLabel),
        selected: selected != null,
        showCheckmark: false,
        onSelected: (_) =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

// ── Resumo consolidado ────────────────────────────────────────────────────────

class _SummarySection extends ConsumerWidget {
  const _SummarySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(reportSummaryProvider);

    return _SectionCard(
      title: 'Resumo do período',
      icon: Icons.summarize_outlined,
      child: summaryAsync.when(
        skipLoadingOnReload: true,
        loading: () => _shimmerSummary(),
        error: (e, _) => _ErrorText(message: e.toString()),
        data: (s) => _SummaryContent(summary: s),
      ),
    );
  }

  Widget _shimmerSummary() => Column(
        children: List.generate(
          3,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: _ShimmerBox(height: 20, width: double.infinity),
          ),
        ),
      );
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({required this.summary});
  final ReportSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'Receitas',
                value: CurrencyFormatter.format(summary.totalIncome),
                color: context.palette.income,
                icon: Icons.arrow_downward_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _KpiTile(
                label: 'Despesas',
                value: CurrencyFormatter.format(summary.totalExpense),
                color: context.palette.expense,
                icon: Icons.arrow_upward_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'Saldo',
                value: CurrencyFormatter.format(summary.balance),
                color: summary.balance >= 0
                    ? context.palette.income
                    : context.palette.expense,
                icon: Icons.account_balance_wallet_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _KpiTile(
                label: 'Transações',
                value: '${summary.transactionCount}',
                color: context.palette.info,
                icon: Icons.receipt_long_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'Gasto médio/dia',
                value: CurrencyFormatter.format(summary.avgExpensePerDay),
                color: context.palette.warning,
                icon: Icons.today_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _KpiTile(
                label: 'Maior despesa',
                value: CurrencyFormatter.format(summary.biggestExpense),
                color: context.palette.danger,
                icon: Icons.warning_amber_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Evolução mensal ───────────────────────────────────────────────────────────

class _EvolutionSection extends ConsumerWidget {
  const _EvolutionSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final evolutionAsync = ref.watch(reportEvolutionProvider);

    return _SectionCard(
      title: 'Evolução mensal',
      icon: Icons.bar_chart_rounded,
      child: evolutionAsync.when(
        skipLoadingOnReload: true,
        loading: () => const _ShimmerBox(height: 200, width: double.infinity),
        error: (e, _) => _ErrorText(message: e.toString()),
        data: (evolution) => ReportBarChart(
          data: evolution,
          showIncome:
              ref.watch(reportFilterProvider.select((f) => f.categoryId)) ==
                  null,
        ),
      ),
    );
  }
}

// ── Despesas por categoria ────────────────────────────────────────────────────

class _CategorySection extends ConsumerWidget {
  const _CategorySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byCategoryAsync = ref.watch(reportByCategoryProvider);
    final filter = ref.watch(reportFilterProvider);

    return _SectionCard(
      title: filter.categoryId == null
          ? 'Despesas por categoria'
          : 'Despesas por subcategoria',
      icon: Icons.donut_large_rounded,
      child: byCategoryAsync.when(
        skipLoadingOnReload: true,
        loading: () => const _ShimmerBox(height: 200, width: double.infinity),
        error: (e, _) => _ErrorText(message: e.toString()),
        data: (cats) => Column(
          children: [
            // Pizza
            SizedBox(
              height: 200,
              child: ReportPieChart(data: cats),
            ),
            const SizedBox(height: AppSpacing.xl),
            // Ranking
            CategoryRankList(
              data: cats,
              onOpen: (item) => context.push(
                AppRoutes.reportEntries,
                extra: ReportTarget.of(item, filter),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Subcategorias com maiores despesas ────────────────────────────────────────

/// Some quando não há despesa com subcategoria ou quando o filtro já mostra as
/// subcategorias de uma categoria.
class _TopSubcategoriesSection extends ConsumerWidget {
  const _TopSubcategoriesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(reportFilterProvider);
    final items = ref.watch(reportTopSubcategoriesProvider).value ?? const [];
    if (items.isEmpty || filter.categoryId != null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: _SectionCard(
        title: 'Subcategorias com maiores despesas',
        icon: Icons.leaderboard_rounded,
        child: Column(
          children: [
            for (final (index, (parent, item)) in items.indexed)
              _AmountRow(
                title: '${index + 1}. ${item.categoryName}',
                subtitle: parent,
                amount: item.total,
                onTap: () => context.push(
                  AppRoutes.reportEntries,
                  extra: ReportTarget.of(item, filter),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.title,
    required this.subtitle,
    required this.amount,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final int amount; // centavos
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.inputRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(amount),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Comparação com o período anterior ─────────────────────────────────────────

class _ComparisonSection extends ConsumerWidget {
  const _ComparisonSection();

  static String _range((DateTime, DateTime) r) =>
      '${DateFormatter.shortDate(r.$1)} a ${DateFormatter.shortDate(r.$2)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return _SectionCard(
      title: 'Comparação com o período anterior',
      icon: Icons.compare_arrows_rounded,
      child: ref.watch(reportComparisonProvider).when(
            skipLoadingOnReload: true,
            loading: () =>
                const _ShimmerBox(height: 120, width: double.infinity),
            error: (e, _) => _ErrorText(message: e.toString()),
            data: (c) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Atual: ${_range(c.range)}', style: muted),
                Text('Anterior: ${_range(c.previousRange)}', style: muted),
                const SizedBox(height: AppSpacing.sm),
                _AmountRow(
                  title: 'Total de despesas',
                  subtitle: 'Antes: ${CurrencyFormatter.format(c.previous)}',
                  amount: c.current,
                  trailing: _Difference(c.difference, c.previous),
                ),
                if (c.items.isNotEmpty) const Divider(),
                for (final item in c.items)
                  _AmountRow(
                    title: item.item.categoryName,
                    subtitle:
                        'Antes: ${CurrencyFormatter.format(item.previous)}',
                    amount: item.current,
                    trailing: _Difference(item.difference, item.previous),
                  ),
              ],
            ),
          ),
    );
  }
}

/// Quanto a despesa subiu ou caiu, em reais e em %.
class _Difference extends StatelessWidget {
  const _Difference(this.difference, this.previous);

  final int difference; // centavos
  final int previous; // centavos

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    if (difference == 0) return Text('Igual', style: style);
    final sign = difference > 0 ? '+' : '-';
    final percent = previous > 0
        ? ' ($sign${(difference.abs() * 100 / previous).round()}%)'
        : '';
    return Text(
      '$sign${CurrencyFormatter.format(difference.abs())}$percent',
      style: style?.copyWith(
        color: difference > 0
            ? context.palette.expense
            : context.palette.income,
      ),
    );
  }
}

// ── Saldo acumulado ───────────────────────────────────────────────────────────

class _BalanceSection extends ConsumerWidget {
  const _BalanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final evolutionAsync = ref.watch(reportEvolutionProvider);

    return _SectionCard(
      title: 'Saldo acumulado',
      icon: Icons.show_chart_rounded,
      child: evolutionAsync.when(
        skipLoadingOnReload: true,
        loading: () => const _ShimmerBox(height: 200, width: double.infinity),
        error: (e, _) => _ErrorText(message: e.toString()),
        data: (evolution) => ReportLineChart(data: evolution),
      ),
    );
  }
}

// ── Componentes utilitários ───────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    size: 18,
                    color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            child,
          ],
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppRadius.inputRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Erro: $message',
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({required this.height, required this.width});
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    final highlight = Theme.of(context).colorScheme.surface;
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: base,
          borderRadius: AppRadius.inputRadius,
        ),
      ),
    );
  }
}
