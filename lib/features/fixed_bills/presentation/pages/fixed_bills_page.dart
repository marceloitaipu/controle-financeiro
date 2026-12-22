// lib/features/fixed_bills/presentation/pages/fixed_bills_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../home/presentation/providers/dashboard_provider.dart';
import '../../../home/presentation/widgets/month_selector.dart';
import '../../domain/fixed_bill.dart';
import '../../domain/fixed_bill_summary.dart';
import '../providers/fixed_bill_providers.dart';
import '../widgets/bill_status_tile.dart';

/// Contas fixas do período: previsto x pago, com lançamento rápido.
class FixedBillsPage extends ConsumerWidget {
  const FixedBillsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final startDay = ref.watch(monthStartDayProvider);
    final statuses = ref.watch(billStatusListProvider(month));
    final allBills = ref.watch(watchFixedBillsProvider).value ?? const [];
    // Inativas e as que não valem neste mês (fora do intervalo de meses).
    final inactive =
        allBills.where((b) => !b.appliesTo(month, startDay)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contas fixas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.table_chart_outlined),
            tooltip: 'Resumo anual',
            onPressed: () => context.push(AppRoutes.annualSummary),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.fixedBillNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Conta fixa'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          const SizedBox(height: AppSpacing.md),
          const MonthSelector(),
          Center(
            child: Text(
              FinancialPeriod.rangeLabel(month, startDay),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...statuses.when(
            loading: () => const [
              Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (e, _) => [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text('Erro ao carregar: $e'),
              ),
            ],
            data: (list) => list.isEmpty
                ? const [_EmptyState()]
                : [
                    _Totals(list: list),
                    for (final s in list)
                      BillStatusTile(
                        status: s,
                        month: month,
                        startDay: startDay,
                        onTap: () =>
                            context.push(AppRoutes.fixedBillNew, extra: s.bill),
                      ),
                  ],
          ),
          if (inactive.isNotEmpty) ...[
            const Divider(height: AppSpacing.xl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                'FORA DESTE MÊS',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            for (final b in inactive)
              ListTile(
                title: Text(b.name),
                subtitle: Text(
                  '${CurrencyFormatter.format(b.expectedAmount)} · '
                  '${_rangeText(b, month, startDay)}',
                ),
                onTap: () => context.push(AppRoutes.fixedBillNew, extra: b),
              ),
          ],
        ],
      ),
    );
  }
}

/// Por que a conta não aparece no mês: inativa ou fora do intervalo.
String _rangeText(FixedBill b, DateTime month, int startDay) {
  if (!b.active) return 'inativa';
  final next = DateTime(month.year, month.month + 1);
  final nextDue = b.dueDateIn(next, startDay);
  if (nextDue != null && b.appliesTo(next, startDay)) {
    return 'próximo vencimento ${DateFormatter.dayMonth(nextDue)}';
  }
  final start = b.startMonth, end = b.endMonth;
  String fmt(DateTime d) => DateFormatter.shortMonthYear(d);
  if (start != null && end != null) return 'de ${fmt(start)} a ${fmt(end)}';
  if (start != null) return 'a partir de ${fmt(start)}';
  if (end != null) return 'até ${fmt(end)}';
  return '';
}

class _Totals extends StatelessWidget {
  const _Totals({required this.list});

  final List<BillStatus> list;

  @override
  Widget build(BuildContext context) {
    final expenses = list.where((s) => !s.bill.isIncome);
    final expected = expenses.fold(0, (t, s) => t + s.bill.expectedAmount);
    final paid = expenses.fold(0, (t, s) => t + s.paid);
    final open = expenses.where((s) => !s.isPaid).length;
    final style = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Previsto', style: style.labelMedium),
                  Text(
                    CurrencyFormatter.format(expected),
                    style: style.titleMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pago', style: style.labelMedium),
                  Text(
                    CurrencyFormatter.format(paid),
                    style: style.titleMedium,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Em aberto', style: style.labelMedium),
                Text('$open', style: style.titleMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 48),
          SizedBox(height: AppSpacing.md),
          Text(
            'Cadastre as contas que se repetem todo mês, como aluguel, '
            'internet e salário. Depois é só tocar em Pagar a cada mês.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
