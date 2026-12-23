import 'package:controle_financeiro/features/accounts/presentation/providers/account_providers.dart';
import 'package:controle_financeiro/features/categories/presentation/providers/category_providers.dart';
import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill.dart';
import 'package:controle_financeiro/features/fixed_bills/presentation/pages/fixed_bill_form_page.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/shared/providers/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> open(WidgetTester tester,
      {DateTime? start, DateTime? end}) async {
    await tester.binding.setSurfaceSize(const Size(600, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        watchCategoriesProvider.overrideWith((ref, _) => Stream.value([])),
        watchAccountsProvider.overrideWith((ref) => Stream.value([])),
      ],
      child: MaterialApp(
        home: FixedBillFormPage(
          bill: FixedBill(
            id: 'a',
            name: 'Aluguel',
            type: TransactionType.expense,
            expectedAmount: 600000,
            dueDay: 19,
            startMonth: start,
            endMonth: end,
          ),
        ),
      ),
    ));
    await tester.pump();
  }

  testWidgets('só dezembro mostra um vencimento em 19/01', (tester) async {
    await open(tester, start: DateTime(2026, 12), end: DateTime(2026, 12));
    expect(find.text('Só um mês'), findsOneWidget);
    expect(find.text('Termina em'), findsNothing);
    expect(find.text('Vence uma vez, em 19/01/2027.'), findsOneWidget);
  });

  testWidgets('intervalo mostra quantas vezes vence', (tester) async {
    await open(tester, start: DateTime(2026, 12), end: DateTime(2027, 1));
    expect(find.text('De um mês até outro'), findsOneWidget);
    expect(find.text('Vence 2 vezes, de 19/01/2027 a 19/02/2027.'),
        findsOneWidget);
  });

  testWidgets('trocar de "todo mês" para "só um mês" mostra o campo',
      (tester) async {
    await open(tester);
    expect(find.text('Mês'), findsNothing);
    await tester.tap(find.text('Todo mês'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Só um mês').last);
    await tester.pumpAndSettle();
    expect(find.text('Mês'), findsOneWidget);
    expect(find.textContaining('Vence uma vez'), findsOneWidget);
  });
}
