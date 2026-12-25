// lib/features/fixed_bills/presentation/pages/annual_summary_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../domain/fixed_bill_summary.dart';
import '../providers/fixed_bill_providers.dart';

const _kMonths = [
  'Jan',
  'Fev',
  'Mar',
  'Abr',
  'Mai',
  'Jun',
  'Jul',
  'Ago',
  'Set',
  'Out',
  'Nov',
  'Dez',
];

/// Resumo do ano no formato da planilha: um mês por coluna, com
/// entradas, saídas, sobra e o pago de cada conta fixa.
class AnnualSummaryPage extends ConsumerStatefulWidget {
  const AnnualSummaryPage({super.key});

  @override
  ConsumerState<AnnualSummaryPage> createState() => _AnnualSummaryPageState();
}

class _AnnualSummaryPageState extends ConsumerState<AnnualSummaryPage> {
  late int _year;

  @override
  void initState() {
    super.initState();
    _year = FinancialPeriod.current(ref.read(monthStartDayProvider)).year;
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(annualSummaryProvider(_year));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumo anual'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Ano anterior',
            onPressed: () => setState(() => _year--),
          ),
          Center(child: Text('$_year')),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: 'Próximo ano',
            onPressed: () => setState(() => _year++),
          ),
        ],
      ),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro ao carregar: $e')),
        data: (s) => _SummaryTable(summary: s),
      ),
    );
  }
}

class _SummaryTable extends StatelessWidget {
  const _SummaryTable({required this.summary});

  final AnnualSummary summary;

  String _fmt(int cents) => cents == 0 ? '–' : CurrencyFormatter.format(cents);

  DataRow _row(
    String label,
    String expected,
    List<int> values,
    int total, {
    Color? color,
    bool bold = false,
  }) {
    final style = TextStyle(
      color: color,
      fontWeight: bold ? FontWeight.w700 : null,
    );
    return DataRow(cells: [
      DataCell(Text(label, style: style)),
      DataCell(Text(expected)),
      for (final v in values) DataCell(Text(_fmt(v), style: style)),
      DataCell(Text(_fmt(total),
          style: style.copyWith(fontWeight: FontWeight.w700))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final p = summary.periods;
    final rows = <DataRow>[
      _row(
        'Entradas',
        CurrencyFormatter.format(summary.expectedIncomePerMonth),
        [for (final x in p) x.income],
        summary.totalIncome,
        color: context.palette.income,
        bold: true,
      ),
      _row(
        'Saídas',
        CurrencyFormatter.format(summary.expectedExpensePerMonth),
        [for (final x in p) x.expense],
        summary.totalExpense,
        color: context.palette.expense,
        bold: true,
      ),
      _row(
        'Sobra',
        CurrencyFormatter.format(
          summary.expectedIncomePerMonth - summary.expectedExpensePerMonth,
        ),
        [for (final x in p) x.balance],
        summary.totalBalance,
        bold: true,
      ),
      for (final b in summary.bills)
        _row(
          b.name,
          CurrencyFormatter.format(b.expectedAmount),
          [for (final x in p) x.paidByBill[b.id] ?? 0],
          summary.paidInYear(b.id),
        ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: AppSpacing.lg,
          headingRowHeight: 40,
          dataRowMinHeight: 36,
          dataRowMaxHeight: 40,
          columns: [
            const DataColumn(label: Text('')),
            const DataColumn(label: Text('Previsto (média/mês)')),
            for (final m in _kMonths) DataColumn(label: Text(m), numeric: true),
            const DataColumn(label: Text('Total'), numeric: true),
          ],
          rows: rows,
        ),
      ),
    );
  }
}
