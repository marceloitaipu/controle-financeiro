// Correções da análise de 26/12/2026.

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:controle_financeiro/core/constants/default_categories.dart';
import 'package:controle_financeiro/core/theme/app_theme.dart';
import 'package:controle_financeiro/core/utils/currency_input_formatter.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/goals/domain/entities/goal.dart';
import 'package:controle_financeiro/features/goals/presentation/widgets/goal_card.dart';
import 'package:controle_financeiro/features/reports/presentation/providers/report_providers.dart';
import 'package:controle_financeiro/features/reports/presentation/widgets/report_pie_chart.dart';
import 'package:controle_financeiro/features/transactions/data/models/transaction_model.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('campo de valor', () {
    test('tem um só espaço depois de R\$', () {
      final f = CurrencyInputFormatter();
      expect(f.formatValue(200), 'R\$ 200,00');
      expect(f.formatValue(1234.56), 'R\$ 1.234,56');
      expect(CurrencyInputFormatter.extractValue(f.formatValue(1234.56)),
          1234.56);
    });

    test('digitar formata do mesmo jeito', () {
      final v = CurrencyInputFormatter().formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '12345'),
      );
      expect(v.text, 'R\$ 123,45');
    });
  });

  group('gasto médio por dia', () {
    final start = DateTime(2026, 12, 25);
    final end = DateTime(2027, 1, 24, 23, 59, 59);

    test('período em curso conta só os dias que já chegaram', () {
      expect(elapsedDays(start, end, DateTime(2026, 12, 25, 8)), 1);
      expect(elapsedDays(start, end, DateTime(2026, 12, 26, 15)), 2);
    });

    test('período encerrado conta todos os dias', () {
      expect(elapsedDays(start, end, DateTime(2027, 3, 1)), 31);
    });

    test('período que ainda não começou conta 1 dia', () {
      expect(elapsedDays(start, end, DateTime(2026, 12, 1)), 1);
    });

    test('despesa com data futura não entra na média', () {
      Transaction expense(DateTime date, int amount) => Transaction(
            id: '$date',
            userId: 'u',
            type: TransactionType.expense,
            amount: amount,
            description: 'x',
            date: date,
            accountId: 'a',
            status: TransactionStatus.completed,
            recurrence: RecurrenceType.none,
            isInstallment: false,
            attachmentUrls: const [],
            createdAt: date,
          );
      final list = [
        expense(DateTime(2026, 12, 25, 9), 1000),
        expense(DateTime(2026, 12, 26, 23, 30), 500),
        expense(DateTime(2027, 1, 10), 90000),
      ];
      expect(spentUntil(list, DateTime(2026, 12, 26, 15)), 1500);
      expect(spentUntil(list, DateTime(2027, 1, 24)), 91500);
    });
  });

  test('o cadastro inicial lista as mesmas categorias que cria', () {
    final created = DefaultCategories.build(userId: 'u', idGenerator: () => 'x');
    for (final type in CategoryType.values) {
      expect(
        DefaultCategories.namesOf(type),
        [for (final c in created) if (c.type == type) c.name],
      );
    }
    expect(
      DefaultCategories.namesOf(CategoryType.income).length +
          DefaultCategories.namesOf(CategoryType.expense).length,
      created.length,
    );
  });

  test('a data do lançamento é gravada sem frações de segundo', () {
    final model = TransactionModel(
      id: 't',
      userId: 'u',
      type: TransactionType.expense,
      amount: 100,
      // Último segundo do período de 25/12 a 24/01.
      date: DateTime(2027, 1, 24, 23, 59, 59, 700),
      description: 'x',
      accountId: 'a',
      status: TransactionStatus.completed,
      recurrence: RecurrenceType.none,
      isInstallment: false,
      attachmentUrls: const [],
      createdAt: DateTime(2027),
    );
    final saved = (model.toFirestore()['date'] as Timestamp).toDate();
    expect(saved, DateTime(2027, 1, 24, 23, 59, 59));
    expect(saved.isAfter(DateTime(2027, 1, 24, 23, 59, 59)), isFalse);
  });

  group('lista de transações', () {
    test('traz 100 de cada vez e "mostrar mais" soma outros 100', () {
      const state = TransactionFilterState();
      expect(state.toFilter().limit, 100);
      expect(state.withMore().toFilter().limit, 200);
      expect(state.withMore().withMore().limit, 300);
    });

    test('mostrar mais mantém os filtros; mudar um filtro volta a 100', () {
      final more = const TransactionFilterState()
          .withType(TransactionType.expense)
          .withCategory('c')
          .withMore();
      expect(more.type, TransactionType.expense);
      expect(more.categoryId, 'c');
      expect(more.limit, 200);
      expect(more.withAccount('a').limit, 100);
    });
  });

  group('tela estreita', () {
    Future<void> pump(WidgetTester tester, Widget child, double width) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: child),
      ));
      await tester.pump();
    }

    testWidgets('o cartão da meta não sobrepõe valor e prazo', (tester) async {
      final goal = Goal(
        id: 'g',
        userId: 'u',
        name: 'Viagem de férias com a família',
        targetAmount: 999999999,
        currentAmount: 888888888,
        deadline: DateTime.now().add(const Duration(days: 232)),
        colorHex: '#1565C0',
        iconCodePoint: 1,
        iconFontFamily: 'MaterialIcons',
        createdAt: DateTime(2026),
      );
      await pump(tester, GoalCard(goal: goal), 300);
      expect(tester.takeException(), isNull);
      final amount = tester.getRect(find.textContaining(' de R\$'));
      final days = tester.getRect(find.textContaining('dias'));
      expect(amount.right, lessThanOrEqualTo(days.left));
    });

    testWidgets('o gráfico de pizza cabe na área dele', (tester) async {
      CategoryExpense item(String name, int total) => CategoryExpense(
            categoryId: name,
            categoryName: name,
            colorHex: '#EF5350',
            iconCodePoint: 1,
            iconFontFamily: 'MaterialIcons',
            total: total,
            percentage: 0.5,
            transactionCount: 1,
          );
      await pump(
        tester,
        SizedBox(
          height: 200,
          child: ReportPieChart(data: [item('Moradia', 100), item('Lazer', 100)]),
        ),
        320,
      );
      expect(tester.takeException(), isNull);
      final area = tester.getSize(find.byType(LayoutBuilder).first);
      final data = tester
          .widget<PieChart>(find.byType(PieChart))
          .data;
      final radius = data.centerSpaceRadius +
          data.sections.map((s) => s.radius).reduce((a, b) => a > b ? a : b);
      expect(radius * 2, lessThanOrEqualTo(area.shortestSide));
    });
  });
}
