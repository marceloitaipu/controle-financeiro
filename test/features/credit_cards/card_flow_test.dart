// Compra no cartão fora do saldo até a fatura ser paga, da tela ao banco.

import 'package:controle_financeiro/core/router/app_routes.dart';
import 'package:controle_financeiro/core/theme/app_theme.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';
import 'package:controle_financeiro/features/credit_cards/domain/invoice_calculator.dart';
import 'package:controle_financeiro/features/credit_cards/presentation/widgets/home_cards_section.dart';
import 'package:controle_financeiro/features/transactions/data/models/transaction_model.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/features/transactions/presentation/pages/transaction_form_page.dart';
import 'package:controle_financeiro/shared/providers/firebase_providers.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late FakeFirebaseFirestore db;
  final now = DateTime.now();
  final lastMonth = DateTime(now.year, now.month - 1, 15);

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    // Com a fonte padrão dos testes, mais larga, a tela de 360 px estoura.
    final inter = FontLoader('Inter');
    for (final f in ['400Regular', '600SemiBold', '700Bold']) {
      inter.addFont(rootBundle.load('assets/fonts/Inter_$f.ttf'));
    }
    await inter.load();
  });

  setUp(() async {
    db = FakeFirebaseFirestore();
    await db.doc('users/u/accounts/a').set({
      'userId': 'u',
      'name': 'Conta Teste',
      'type': 'checking',
      'balance': 100000,
      'colorHex': '#1565C0',
      'iconCodePoint': 1,
      'iconFontFamily': 'MaterialIcons',
      'includeInTotal': true,
      'isActive': true,
      'createdAt': DateTime(2026),
    });
  });

  Future<void> addCard() => db.doc('users/u/credit_cards/c').set({
        'userId': 'u',
        'name': 'Cartão Teste',
        'brand': 'visa',
        'lastFourDigits': '1234',
        'creditLimit': 500000,
        // Fecha dia 1: o mês passado está sempre fechado e o atual, aberto.
        'closingDay': 1,
        'dueDay': 10,
        'colorHex': '#000000',
        'isActive': true,
        'createdAt': DateTime(2026),
      });

  Transaction expense({
    required String id,
    required int amount,
    required DateTime date,
    String accountId = '',
    String? cardId = 'c',
  }) =>
      Transaction(
        id: id,
        userId: 'u',
        type: TransactionType.expense,
        amount: amount,
        date: date,
        description: 'Compra $id',
        accountId: accountId,
        creditCardId: cardId,
        balanceApplied: accountId.isNotEmpty,
        createdAt: date,
      );

  Future<void> save(Transaction t) => db
      .doc('users/u/transactions/${t.id}')
      .set(TransactionModel.fromEntity(t).toFirestore(isCreate: true));

  Future<Object?> balance() async =>
      (await db.doc('users/u/accounts/a').get()).data()!['balance'];

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/tela',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Text('voltou'),
          routes: [
            GoRoute(path: 'tela', builder: (_, __) => Scaffold(body: home)),
          ],
        ),
        GoRoute(
          path: AppRoutes.creditCardNew,
          name: AppRoutes.creditCardNewName,
          builder: (_, __) => const Text('novo cartão'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        firebaseFirestoreProvider.overrideWithValue(db),
        currentUserIdProvider.overrideWithValue('u'),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  test('a pagar: as fechadas e só a que recebe compras', () {
    Invoice invoice(String ym, InvoiceStatus status, [int total = 100]) =>
        Invoice(
          id: ym,
          userId: 'u',
          creditCardId: 'c',
          yearMonth: ym,
          closingDate: DateTime(2027),
          dueDate: DateTime(2027),
          totalAmount: total,
          status: status,
          createdAt: DateTime(2027),
        );
    final list = payableInvoices([
      invoice('2027-04', InvoiceStatus.open),
      invoice('2027-03', InvoiceStatus.open),
      invoice('2027-02', InvoiceStatus.closed),
      invoice('2027-01', InvoiceStatus.closed, 0),
      invoice('2026-12', InvoiceStatus.paid),
      invoice('2026-11', InvoiceStatus.closed),
    ]);
    expect(list.map((i) => i.yearMonth), ['2026-11', '2027-02', '2027-03']);
  });

  testWidgets('sem cartão, o início convida a cadastrar', (tester) async {
    await pump(tester, const HomeCardsSection());
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();
    expect(find.text('novo cartão'), findsOneWidget);
  });

  testWidgets('pagar a fatura fechada desconta a soma do saldo',
      (tester) async {
    await addCard();
    await save(expense(id: '1', amount: 1000, date: lastMonth));
    await save(expense(id: '2', amount: 2550, date: lastMonth));
    await save(expense(id: '3', amount: 700, date: now));
    await pump(tester, const HomeCardsSection());

    expect(tester.takeException(), isNull);
    expect(find.textContaining('35,50'), findsOneWidget);
    expect(find.textContaining('7,00'), findsOneWidget);
    expect(await balance(), 100000);

    // Só a fatura fechada tem botão.
    await tester.tap(find.text('Pagar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('964,50'), findsOneWidget);
    await tester.tap(find.text('Pagar').last);
    await tester.pumpAndSettle();

    expect(await balance(), 100000 - 3550);
    expect(find.text('Pagar'), findsNothing);
    expect(find.textContaining('7,00'), findsOneWidget);
  });

  testWidgets('cancelar não paga', (tester) async {
    await addCard();
    await save(expense(id: '1', amount: 1000, date: lastMonth));
    await pump(tester, const HomeCardsSection());
    await tester.tap(find.text('Pagar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await balance(), 100000);
    expect(find.text('Pagar'), findsOneWidget);
  });

  testWidgets('compra nova no cartão não mexe no saldo', (tester) async {
    await addCard();
    await pump(
      tester,
      const TransactionFormPage(transactionType: 'expense', creditCardId: 'c'),
    );
    expect(find.textContaining('Entra na fatura de'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '5000');
    await tester.enterText(find.byType(TextFormField).at(1), 'Mercado');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final saved = (await db.collection('users/u/transactions').get()).docs;
    expect(saved.single['creditCardId'], 'c');
    expect(saved.single['accountId'], '');
    expect(saved.single['amount'], 5000);
    expect(await balance(), 100000);
  });

  testWidgets('despesa da conta passa para o cartão e volta para o saldo',
      (tester) async {
    await addCard();
    final tx = expense(
        id: '1', amount: 1000, date: now, accountId: 'a', cardId: null);
    await save(tx);
    await pump(tester, TransactionFormPage(transaction: tx));
    await tester.tap(find.text('Pagar com cartão de crédito'));
    await tester.pumpAndSettle();
    // O único cartão já vem escolhido.
    expect(find.textContaining('Cartão Teste'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final saved = await db.doc('users/u/transactions/1').get();
    expect(saved['creditCardId'], 'c');
    expect(saved['accountId'], '');
    expect(await balance(), 101000);
  });

  testWidgets('avisa quando a fatura da data já foi paga', (tester) async {
    await addCard();
    final ym = computeInvoiceYearMonth(now, 1);
    final [y, m] = ym.split('-').map(int.parse).toList();
    await db.doc('users/u/credit_cards/c/invoices/$ym').set({
      'userId': 'u',
      'creditCardId': 'c',
      'yearMonth': ym,
      'closingDate': DateTime(y, m),
      'dueDate': DateTime(y, m, 10),
      'totalAmount': 100,
      'status': 'paid',
      'createdAt': now,
    });
    await pump(
      tester,
      const TransactionFormPage(transactionType: 'expense', creditCardId: 'c'),
    );
    expect(find.textContaining('já foi paga'), findsOneWidget);
  });
}
