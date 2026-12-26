// lib/features/transactions/presentation/pages/transaction_detail_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../accounts/presentation/providers/account_providers.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../credit_cards/presentation/providers/credit_card_providers.dart';
import '../../domain/entities/transaction.dart';
import '../providers/transaction_providers.dart';

/// Tela de detalhe de uma transação.
///
/// [transaction] pode ser fornecido diretamente (via `extra` do router) ou
/// carregado pelo [transactionByIdProvider] (deep link / recarregamento).
class TransactionDetailPage extends ConsumerWidget {
  const TransactionDetailPage({
    super.key,
    required this.transactionId,
    this.transaction,
  });

  final String transactionId;
  final Transaction? transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(transactionByIdProvider(transactionId));
    // A transação da stream vem primeiro: a passada na navegação envelhece
    // depois de uma edição. Ela só cobre o carregamento.
    final current = txAsync.value ?? transaction;
    if (current != null) return _DetailContent(transaction: current);

    return txAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Detalhe')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Detalhe')),
        body: Center(
          child: Text(
            'Erro ao carregar transação.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      ),
      data: (tx) {
        if (tx == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalhe')),
            body: const Center(child: Text('Transação não encontrada.')),
          );
        }
        return _DetailContent(transaction: tx);
      },
    );
  }
}

class _DetailContent extends ConsumerWidget {
  const _DetailContent({required this.transaction});
  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final tx = transaction;

    final typeColor = switch (tx.type) {
      TransactionType.income => context.palette.income,
      TransactionType.expense => context.palette.expense,
      TransactionType.transfer => context.palette.transfer,
    };

    final typeLabel = switch (tx.type) {
      TransactionType.income => 'Receita',
      TransactionType.expense => 'Despesa',
      TransactionType.transfer => 'Transferência',
    };

    final statusLabel = switch (tx.status) {
      TransactionStatus.completed => 'Pago',
      TransactionStatus.pending =>
        tx.autoComplete ? 'Pendente, paga sozinha na data' : 'Pendente',
      TransactionStatus.cancelled => 'Cancelado',
    };

    final statusColor = switch (tx.status) {
      TransactionStatus.completed => context.palette.success,
      TransactionStatus.pending => context.palette.warning,
      TransactionStatus.cancelled => colorScheme.onSurfaceVariant,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhe'),
        actions: [
          // Botão de excluir
          IconButton(
            icon: Icon(Icons.delete_outline, color: colorScheme.error),
            tooltip: 'Excluir',
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl2),
        children: [
          // ── Header: valor + tipo ──────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl2),
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: typeColor.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    typeLabel,
                    style: TextStyle(
                      color: typeColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  CurrencyFormatter.format(tx.amount),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: typeColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  tx.description,
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl2),

          // ── Informações ───────────────────────────────────────────────────
          _InfoTile(
            icon: Icons.calendar_today_outlined,
            label: 'Data',
            value: DateFormatter.shortDate(tx.date),
          ),
          _InfoTile(
            icon: Icons.circle_outlined,
            label: 'Status',
            value: statusLabel,
            valueColor: statusColor,
          ),
          if (tx.creditCardId != null)
            _CardTile(cardId: tx.creditCardId!)
          else
            _AccountTile(
              accountId: tx.accountId,
              label: tx.type == TransactionType.transfer
                  ? 'Conta origem'
                  : 'Conta',
            ),
          if (tx.destinationAccountId != null)
            _AccountTile(
              accountId: tx.destinationAccountId!,
              label: 'Conta destino',
            ),
          if (tx.categoryId != null)
            _CategoryTile(
              categoryId: tx.categoryId!,
              subcategoryId: tx.subcategoryId,
            ),
          if (tx.notes != null && tx.notes!.isNotEmpty)
            _InfoTile(
              icon: Icons.notes_outlined,
              label: 'Notas',
              value: tx.notes!,
            ),
          _InfoTile(
            icon: Icons.access_time_outlined,
            label: 'Criado em',
            value: DateFormatter.relativeWithTime(tx.createdAt),
          ),

          const SizedBox(height: AppSpacing.xl3),

          // ── Botão Editar ──────────────────────────────────────────────────
          FilledButton.icon(
            onPressed: () => context.pushNamed(
              AppRoutes.transactionNewName,
              extra: tx,
            ),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Editar transação'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir transação'),
        content: const Text(
          'Esta ação é irreversível. O saldo da conta será ajustado automaticamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await ref
          .read(transactionProvider.notifier)
          .deleteTransaction(transaction);

      if (success && context.mounted) {
        context.pop();
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao excluir transação.')),
        );
      }
    }
  }
}

// ── Aux tiles ─────────────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor ?? colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile({required this.accountId, required this.label});
  final String accountId;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(watchAccountsProvider);
    final account = accountsAsync.value
        ?.where((a) => a.id == accountId)
        .firstOrNull;

    return _InfoTile(
      icon: Icons.account_balance_wallet_outlined,
      label: label,
      value: account?.name ?? (accountsAsync.hasValue ? 'Conta excluída' : '—'),
    );
  }
}

class _CardTile extends ConsumerWidget {
  const _CardTile({required this.cardId});
  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref
        .watch(watchCreditCardsProvider)
        .value
        ?.where((c) => c.id == cardId)
        .firstOrNull;
    return _InfoTile(
      icon: Icons.credit_card_outlined,
      label: 'Cartão',
      value: card?.name ?? '—',
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.categoryId, this.subcategoryId});
  final String categoryId;
  final String? subcategoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookup = ref.watch(categoryLookupProvider);
    final cat = lookup.category(categoryId);
    final sub = lookup.subcategory(subcategoryId);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(
            sub?.icon ?? cat?.icon ?? Icons.category_outlined,
            size: 20,
            color: cat != null
                ? context.palette.readable(sub?.colorIn(cat) ?? cat.color)
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Categoria',
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                lookup.label(categoryId, subcategoryId) ?? '—',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          ),
        ],
      ),
    );
  }
}
