// lib/features/home/presentation/widgets/quick_actions_row.dart

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Linha de atalhos rápidos no dashboard.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    // Rola na horizontal: oito atalhos não cabem lado a lado em telas
    // estreitas.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          _QuickAction(
            icon: Icons.add_circle_outline_rounded,
            label: 'Receita',
            color: context.palette.income,
            onTap: () => context.pushNamed(
              AppRoutes.transactionNewName,
              queryParameters: {'type': 'income'},
            ),
          ),
          _QuickAction(
            icon: Icons.remove_circle_outline_rounded,
            label: 'Despesa',
            color: context.palette.expense,
            onTap: () => context.pushNamed(
              AppRoutes.transactionNewName,
              queryParameters: {'type': 'expense'},
            ),
          ),
          _QuickAction(
            icon: Icons.swap_horiz_rounded,
            label: 'Transferir',
            color: Theme.of(context).colorScheme.primary,
            onTap: () => context.pushNamed(
              AppRoutes.transactionNewName,
              queryParameters: {'type': 'transfer'},
            ),
          ),
          _QuickAction(
            icon: Icons.receipt_long_outlined,
            label: 'Contas fixas',
            color: Theme.of(context).colorScheme.primary,
            onTap: () => context.push(AppRoutes.fixedBills),
          ),
          _QuickAction(
            icon: Icons.account_balance_outlined,
            label: 'Contas',
            color: Theme.of(context).colorScheme.primary,
            onTap: () => context.push(AppRoutes.accounts),
          ),
          _QuickAction(
            icon: Icons.flag_outlined,
            label: 'Metas',
            color: Theme.of(context).colorScheme.primary,
            onTap: () => context.push(AppRoutes.goals),
          ),
          _QuickAction(
            icon: Icons.pie_chart_outline_rounded,
            label: 'Orçamentos',
            color: Theme.of(context).colorScheme.primary,
            onTap: () => context.push(AppRoutes.budgets),
          ),
          _QuickAction(
            icon: Icons.bar_chart_rounded,
            label: 'Relatórios',
            color: Theme.of(context).colorScheme.primary,
            onTap: () => context.push(AppRoutes.reports),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
