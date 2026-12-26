// lib/features/backup/presentation/widgets/snapshot_table.dart

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/data_snapshot.dart';

/// Quantidades e saldos de um retrato dos dados. Com [after], mostra as duas
/// colunas e marca o que ficou diferente.
class SnapshotTable extends StatelessWidget {
  const SnapshotTable({super.key, required this.before, this.after});

  final DataSnapshot before;
  final DataSnapshot? after;

  @override
  Widget build(BuildContext context) {
    final after = this.after;
    final money = CurrencyFormatter.format;
    final accountIds = {...before.balances.keys, ...?after?.balances.keys};

    TableRow row(String label, String a, String? b, {bool bold = false}) {
      final style = TextStyle(
        fontSize: 13,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      );
      Widget cell(String text,
              {TextAlign align = TextAlign.end, Color? color}) =>
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.xs,
              horizontal: AppSpacing.xs,
            ),
            child: Text(
              text,
              textAlign: align,
              style: style.copyWith(color: color),
            ),
          );
      return TableRow(children: [
        cell(label, align: TextAlign.start),
        cell(a),
        if (after != null)
          cell(b ?? '', color: a == b ? null : context.palette.warning),
      ]);
    }

    String balance(DataSnapshot? s, String id) {
      final account = s?.balances[id];
      return account == null ? '—' : money(account.balance);
    }

    return Table(
      columnWidths: const {0: FlexColumnWidth(1.4)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        if (after != null) row('', 'Antes', 'Depois', bold: true),
        for (final MapEntry(key: name, value: label)
            in kCollectionLabels.entries)
          row(
            label,
            '${before.counts[name] ?? 0}',
            '${after?.counts[name] ?? 0}',
          ),
        for (final (label, type) in const [
          ('Total de receitas', 'income'),
          ('Total de despesas', 'expense'),
          ('Total de transferências', 'transfer'),
        ])
          row(
            label,
            money(before.transactionTotal(type)),
            after == null ? null : money(after.transactionTotal(type)),
          ),
        for (final id in accountIds)
          row(
            'Saldo: ${(before.balances[id] ?? after?.balances[id])!.name}',
            balance(before, id),
            balance(after, id),
          ),
        row(
          'Saldo somado',
          money(before.totalBalance),
          after == null ? null : money(after.totalBalance),
          bold: true,
        ),
      ],
    );
  }
}

/// Resultado de uma conferência: verde quando bateu, laranja quando não.
class CheckResult extends StatelessWidget {
  const CheckResult({super.key, required this.ok, required this.text});

  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = ok ? context.palette.success : context.palette.warning;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ok ? Icons.verified_outlined : Icons.warning_amber_rounded,
          color: color,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: TextStyle(color: color))),
      ],
    );
  }
}
