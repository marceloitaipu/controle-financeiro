// lib/features/reports/presentation/pages/report_entries_page.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../transactions/presentation/widgets/transaction_list_tile.dart';
import '../providers/report_providers.dart';
import '../widgets/report_bar_chart.dart';

/// Lançamentos que compõem um total do relatório, com a evolução mensal.
class ReportEntriesPage extends ConsumerWidget {
  const ReportEntriesPage({super.key, required this.target});

  /// Nulo quando a página é aberta direto pelo endereço.
  final ReportTarget? target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final target = this.target;
    if (target == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lançamentos')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go(AppRoutes.reports),
            child: const Text('Abrir relatórios'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(target.title)),
      body: ref.watch(reportEntriesProvider(target)).when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Erro: $e')),
            data: (entries) => ListView.builder(
              // Os lançamentos já têm margem lateral própria.
              padding: AppSpacing.pagePadding.copyWith(left: 0, right: 0),
              itemCount: entries.transactions.length + 1,
              itemBuilder: (context, i) {
                if (i > 0) {
                  final t = entries.transactions[i - 1];
                  return TransactionListTile(
                    transaction: t,
                    onTap: () => context.push(
                      AppRoutes.transactionDetailPath(t.id),
                      extra: t,
                    ),
                  );
                }
                return Padding(
                  padding: AppSpacing.pagePadding.copyWith(top: 0, bottom: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        CurrencyFormatter.format(entries.total),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.palette.expense,
                        ),
                      ),
                      Text(
                        '${DateFormatter.shortDate(target.start)} a '
                        '${DateFormatter.shortDate(target.end)} · '
                        '${entries.transactions.length} '
                        '${entries.transactions.length == 1 ? 'lançamento' : 'lançamentos'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      AppSpacing.vXl,
                      Text('Evolução mensal',
                          style: theme.textTheme.titleSmall),
                      AppSpacing.vMd,
                      ReportBarChart(
                          data: entries.evolution, showIncome: false),
                      AppSpacing.vXl,
                      Text('Lançamentos', style: theme.textTheme.titleSmall),
                      AppSpacing.vSm,
                    ],
                  ),
                );
              },
            ),
          ),
    );
  }
}
