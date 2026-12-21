import 'package:controle_financeiro/core/theme/app_theme.dart';
import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill.dart';
import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill_summary.dart';
import 'package:controle_financeiro/features/fixed_bills/presentation/widgets/bill_status_tile.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('botão Pagar não espreme o nome da conta', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: BillStatusTile(
          status: BillStatus(
            bill: const FixedBill(
              id: 'a',
              name: 'Aluguel',
              type: TransactionType.expense,
              expectedAmount: 600000,
              dueDay: 19,
            ),
            paid: 0,
            dueDate: DateTime(2026, 12, 19),
          ),
          month: DateTime(2026, 12),
          startDay: 25,
        ),
      ),
    ));

    expect(tester.takeException(), isNull);
    final title = tester.getSize(find.text('Aluguel'));
    final button = tester.getSize(find.text('Pagar'));
    expect(title.height, lessThan(40));
    expect(title.width, greaterThan(button.width));
    expect(tester.getSize(find.byType(FilledButton)).width, lessThan(300));
  });
}
