// lib/features/home/presentation/widgets/recent_transactions_list.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';

/// Lista das últimas transações para o dashboard.
class RecentTransactionsList extends ConsumerWidget {
  const RecentTransactionsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(watchRecentTransactionsProvider);

    return transactionsAsync.when(
      loading: () => _buildShimmer(context),
      error: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Não foi possível carregar as transações.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            TextButton(
              onPressed: () => ref.invalidate(watchRecentTransactionsProvider),
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      ),
      data: (transactions) {
        if (transactions.isEmpty) {
          return _buildEmpty(context);
        }
        return Column(
          children: transactions
              .take(7)
              .map((tx) => _TransactionTile(transaction: tx))
              .toList(),
        );
      },
    );
  }

  Widget _buildShimmer(BuildContext context) {
    return Column(
      children: List.generate(
        5,
        (_) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          child: Shimmer.fromColors(
            baseColor: context.palette.shimmerBase,
            highlightColor: context.palette.shimmerHighlight,
            child: Container(
              height: 64,
              decoration: const BoxDecoration(
                color: Colors.grey,
                borderRadius: AppRadius.cardRadius,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl2,
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Nenhuma transação ainda',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final Transaction transaction;

  Color _amountColor(BuildContext context) => switch (transaction.type) {
        TransactionType.income => context.palette.income,
        TransactionType.expense => context.palette.expense,
        TransactionType.transfer => context.palette.transfer,
      };

  IconData get _typeIcon => switch (transaction.type) {
        TransactionType.income => Icons.arrow_circle_up_outlined,
        TransactionType.expense => Icons.arrow_circle_down_outlined,
        TransactionType.transfer => Icons.swap_horiz_outlined,
      };

  String get _amountPrefix => switch (transaction.type) {
        TransactionType.income => '+',
        TransactionType.expense => '-',
        TransactionType.transfer => '',
      };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(
        AppRoutes.transactionDetailPath(transaction.id),
        extra: transaction,
      ),
      child: Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: AppRadius.cardRadius,
        boxShadow: AppShadows.sm,
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _amountColor(context).withValues(alpha: 0.12),
              borderRadius: AppRadius.chipRadius,
            ),
            child: Icon(_typeIcon, color: _amountColor(context), size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    DateFormatter.relative(transaction.date),
                    if (transaction.status == TransactionStatus.pending)
                      'pendente',
                  ].join(' · '),
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$_amountPrefix${CurrencyFormatter.format(transaction.amount)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _amountColor(context),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
