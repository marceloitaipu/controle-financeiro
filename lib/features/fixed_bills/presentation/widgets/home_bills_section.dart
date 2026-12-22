// lib/features/fixed_bills/presentation/widgets/home_bills_section.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../../shared/widgets/section_header.dart';
import '../providers/fixed_bill_providers.dart';
import 'bill_status_tile.dart';

/// Seção do início com as contas fixas ainda em aberto no período.
class HomeBillsSection extends ConsumerWidget {
  const HomeBillsSection({super.key, required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startDay = ref.watch(monthStartDayProvider);
    final list = ref.watch(billStatusListProvider(month)).value;
    if (list == null) return const SizedBox.shrink();

    final hasBills =
        ref.watch(watchFixedBillsProvider).value?.isNotEmpty ?? false;
    final open = list.where((s) => !s.isPaid).toList();
    final header = SectionHeader(
      title: 'CONTAS DO MÊS',
      actionLabel: list.isEmpty && !hasBills ? 'Cadastrar' : 'Ver todas',
      onAction: () => context.push(AppRoutes.fixedBills),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
    );

    if (list.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              hasBills
                  ? 'Nenhuma conta vence neste período.'
                  : 'Cadastre aluguel, internet, salário e outras contas do '
                      'mês para ver o que falta pagar.',
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (open.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text('Tudo pago neste mês.'),
          )
        else
          for (final s in open.take(5))
            BillStatusTile(status: s, month: month, startDay: startDay),
        if (open.length > 5)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text('e mais ${open.length - 5} em aberto'),
          ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
