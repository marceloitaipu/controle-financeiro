// lib/features/credit_cards/presentation/widgets/pay_invoice_dialog.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/presentation/providers/account_providers.dart';
import '../../../transactions/presentation/widgets/account_picker_sheet.dart';
import '../../domain/entities/credit_card.dart';
import '../../domain/entities/invoice.dart';
import '../providers/credit_card_providers.dart';

/// Confirma e paga [invoice], descontando o total da conta escolhida.
Future<void> showPayInvoiceDialog(
  BuildContext context, {
  required Invoice invoice,
  CreditCard? card,
}) async {
  final paid = await showDialog<bool>(
    context: context,
    builder: (_) => _PayInvoiceDialog(invoice: invoice, card: card),
  );
  if (paid == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Fatura paga. ${CurrencyFormatter.format(invoice.totalAmount)} '
          'saíram do saldo.',
        ),
      ),
    );
  }
}

class _PayInvoiceDialog extends ConsumerStatefulWidget {
  const _PayInvoiceDialog({required this.invoice, this.card});

  final Invoice invoice;
  final CreditCard? card;

  @override
  ConsumerState<_PayInvoiceDialog> createState() => _PayInvoiceDialogState();
}

class _PayInvoiceDialogState extends ConsumerState<_PayInvoiceDialog> {
  String? _pickedAccountId;
  String? _error;

  /// A conta escolhida aqui, a padrão do cartão ou a única que existe.
  Account? _resolveAccount(List<Account> accounts) {
    final id = _pickedAccountId ?? widget.card?.paymentAccountId;
    return accounts.where((a) => a.id == id).firstOrNull ??
        (accounts.length == 1 ? accounts.single : null);
  }

  Future<void> _pickAccount(Account? current) async {
    final picked = await showAccountPicker(
      context: context,
      ref: ref,
      selectedId: current?.id,
      title: 'Conta para pagamento',
    );
    if (picked != null && mounted) {
      setState(() => _pickedAccountId = picked.id);
    }
  }

  Future<void> _pay(Account account) async {
    setState(() => _error = null);
    final success = await ref.read(payInvoiceProvider.notifier).payInvoice(
          invoice: widget.invoice,
          paymentAccountId: account.id,
        );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = ref.read(payInvoiceProvider).error?.toString() ??
          'Erro ao pagar fatura.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final invoice = widget.invoice;
    final accounts = ref.watch(watchAccountsProvider).value;
    final account = _resolveAccount(accounts ?? const []);
    final isPaying = ref.watch(payInvoiceProvider).isLoading;
    final cardName = widget.card?.name;

    return PopScope(
      // Fechar no meio do pagamento esconderia o resultado.
      canPop: !isPaying,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Pagar fatura?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text([
              if (cardName != null) cardName,
              DateFormatter.monthYear(DateTime.parse('${invoice.yearMonth}-01')),
            ].join(' · ')),
            Text(
              CurrencyFormatter.format(invoice.totalAmount),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.md),
            if (accounts != null && accounts.isEmpty)
              const Text('Cadastre uma conta para pagar a fatura.')
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text(account?.name ?? 'Escolher a conta'),
                subtitle: account == null
                    ? null
                    : Text(
                        'Saldo depois de pagar: '
                        '${CurrencyFormatter.format(account.balance - invoice.totalAmount)}',
                      ),
                trailing: const Icon(Icons.chevron_right),
                onTap: isPaying ? null : () => _pickAccount(account),
              ),
            if (invoice.status == InvoiceStatus.open) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Esta fatura só fecha em '
                '${DateFormatter.shortDate(invoice.closingDate)}. Se pagar '
                'agora, compras feitas até lá não serão descontadas do saldo.',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: TextStyle(color: scheme.error)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: isPaying ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed:
                account == null || isPaying ? null : () => _pay(account),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            child: Text(isPaying ? 'Pagando...' : 'Pagar'),
          ),
        ],
      ),
    );
  }
}
