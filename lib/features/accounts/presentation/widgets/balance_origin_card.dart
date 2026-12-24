// lib/features/accounts/presentation/widgets/balance_origin_card.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/balance_origin.dart';
import '../../domain/entities/account.dart';
import '../providers/account_providers.dart';

/// Mostra de onde vem o saldo da conta e permite corrigi-lo.
class BalanceOriginCard extends ConsumerWidget {
  const BalanceOriginCard({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mantém o notifier vivo enquanto a correção é gravada.
    ref.watch(accountProvider);
    final transactions =
        ref.watch(watchAccountTransactionsProvider(account.id)).value;
    final theme = Theme.of(context);

    Widget row(String label, int cents, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
              Text(
                CurrencyFormatter.format(cents),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        );

    final List<Widget> rows;
    if (transactions == null) {
      rows = const [LinearProgressIndicator()];
    } else {
      final origin = BalanceOrigin.of(
        accountId: account.id,
        balance: account.balance,
        transactions: transactions,
      );
      rows = [
        row('Saldo inicial e correções', origin.initial),
        row('Receitas', origin.income),
        row('Despesas', -origin.expense),
        if (origin.transfers != 0) row('Transferências', origin.transfers),
        const Divider(),
        row('Saldo atual', origin.balance, bold: true),
        if (origin.outside > 0)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              '${origin.outside} lançamento(s) importado(s) da planilha não '
              'entram neste saldo.',
              style: theme.textTheme.bodySmall,
            ),
          ),
      ];
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('De onde vem este saldo', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          ...rows,
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _fixBalance(context, ref),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: const Text('Corrigir saldo'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fixBalance(BuildContext context, WidgetRef ref) async {
    final value = await showDialog<int>(
      context: context,
      builder: (_) => _FixBalanceDialog(balance: account.balance),
    );
    if (value == null || value == account.balance) return;
    final ok = await ref
        .read(accountProvider.notifier)
        .adjustBalance(account.id, value - account.balance);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(ok ? 'Saldo corrigido.' : 'Não foi possível corrigir o saldo.'),
    ));
  }
}

class _FixBalanceDialog extends StatefulWidget {
  const _FixBalanceDialog({required this.balance});

  final int balance;

  @override
  State<_FixBalanceDialog> createState() => _FixBalanceDialogState();
}

class _FixBalanceDialogState extends State<_FixBalanceDialog> {
  late final TextEditingController _controller;
  late bool _negative = widget.balance < 0;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: CurrencyInputFormatter().formatValue(widget.balance.abs() / 100),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final cents =
        (CurrencyInputFormatter.extractValue(_controller.text) * 100).round();
    Navigator.of(context).pop(_negative ? -cents : cents);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Corrigir saldo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Digite o saldo que aparece no banco agora. Os lançamentos não '
            'mudam.',
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [CurrencyInputFormatter()],
            decoration: const InputDecoration(
              labelText: 'Saldo atual',
              hintText: 'R\$ 0,00',
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Saldo negativo'),
            value: _negative,
            onChanged: (v) => setState(() => _negative = v ?? false),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(onPressed: _confirm, child: const Text('Salvar')),
      ],
    );
  }
}
