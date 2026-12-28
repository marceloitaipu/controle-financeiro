// lib/features/credit_cards/presentation/widgets/home_cards_section.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../domain/entities/credit_card.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/invoice_calculator.dart';
import '../providers/credit_card_providers.dart';
import 'pay_invoice_dialog.dart';

/// Seção do início com a soma das compras de cada cartão, ainda fora do
/// saldo, e o botão de pagar a fatura fechada.
class HomeCardsSection extends ConsumerWidget {
  const HomeCardsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(watchCreditCardsProvider).value;
    if (cards == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'CARTÃO DE CRÉDITO',
            actionLabel: cards.isEmpty ? 'Cadastrar' : 'Ver todos',
            onAction: () => cards.isEmpty
                ? context.pushNamed(AppRoutes.creditCardNewName)
                : context.push(AppRoutes.creditCards),
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          ),
          if (cards.isEmpty)
            const Text(
              'Cadastre seu cartão para somar as compras sem mexer no saldo. '
              'O total só sai da conta quando você paga a fatura.',
            )
          else
            for (final (i, card) in cards.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              _CardInvoices(card: card),
            ],
        ],
      ),
    );
  }
}

/// Um cartão com as faturas que há para pagar.
class _CardInvoices extends ConsumerWidget {
  const _CardInvoices({required this.card});

  final CreditCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final async = ref.watch(watchInvoicesProvider(card.id));
    final invoices = async.value;
    final payable = payableInvoices(invoices ?? const []);

    return Material(
      color: context.palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardRadius,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(
          AppRoutes.creditCardDetailName,
          pathParameters: {'cardId': card.id},
          extra: card,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.credit_card_outlined, color: scheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.pushNamed(
                      AppRoutes.transactionNewName,
                      queryParameters: {
                        'type': 'expense',
                        'creditCardId': card.id,
                      },
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Compra'),
                  ),
                ],
              ),
              if (async.hasError)
                const Text('Não foi possível carregar as compras.')
              else if (invoices == null)
                const LinearProgressIndicator()
              else if (payable.isEmpty)
                const Text('Nenhuma compra para pagar.')
              else
                for (final invoice in payable)
                  _InvoiceRow(invoice: invoice, card: card),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.invoice, required this.card});

  final Invoice invoice;
  final CreditCard card;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isClosed = invoice.status == InvoiceStatus.closed;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    CurrencyFormatter.format(invoice.totalAmount),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: context.palette.expense,
                    ),
                  ),
                ),
                Text(
                  isClosed
                      ? 'Fatura fechada · vence '
                          '${DateFormatter.dayMonth(invoice.dueDate)}'
                      : 'Ainda não saiu do saldo · a fatura fecha '
                          '${DateFormatter.dayMonth(invoice.closingDate)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isClosed) ...[
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: () =>
                  showPayInvoiceDialog(context, invoice: invoice, card: card),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              child: const Text('Pagar'),
            ),
          ],
        ],
      ),
    );
  }
}
