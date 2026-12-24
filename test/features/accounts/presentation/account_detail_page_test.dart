import 'package:controle_financeiro/features/accounts/data/datasources/account_remote_datasource.dart';
import 'package:controle_financeiro/features/accounts/data/models/account_model.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/accounts/presentation/pages/account_detail_page.dart';
import 'package:controle_financeiro/shared/providers/firebase_providers.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('mostra a origem do saldo e permite corrigir', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final account = Account(
      id: 'a1',
      userId: 'u1',
      name: 'Conta Principal',
      type: AccountType.checking,
      balance: 621897,
      colorHex: '#1565C0',
      iconCodePoint: Icons.account_balance_wallet_rounded.codePoint,
      iconFontFamily: 'MaterialIcons',
      includeInTotal: true,
      createdAt: DateTime(2026, 12, 20),
    );
    final firestore = FakeFirebaseFirestore();
    await AccountRemoteDataSourceImpl(firestore: firestore)
        .createAccount(AccountModel.fromEntity(account));

    await tester.pumpWidget(ProviderScope(
      overrides: [
        firebaseFirestoreProvider.overrideWithValue(firestore),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        home: AccountDetailPage(accountId: 'a1', account: account),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Saldo inicial e correções'), findsOneWidget);

    await tester.tap(find.text('Corrigir saldo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '10000');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final saved = await firestore.doc('users/u1/accounts/a1').get();
    expect(saved.data()!['balance'], 10000);
    expect(find.textContaining('100,00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('excluir apaga a conta e fecha a tela', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final firestore = FakeFirebaseFirestore();
    final account = Account(
      id: 'a1',
      userId: 'u1',
      name: 'Conta Principal',
      type: AccountType.checking,
      balance: 621897,
      colorHex: '#1565C0',
      iconCodePoint: Icons.account_balance_wallet_rounded.codePoint,
      iconFontFamily: 'MaterialIcons',
      includeInTotal: true,
      createdAt: DateTime(2026, 12, 20),
    );
    await AccountRemoteDataSourceImpl(firestore: firestore)
        .createAccount(AccountModel.fromEntity(account));
    final router = GoRouter(
      initialLocation: '/conta',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Text('início'),
          routes: [
            GoRoute(
              path: 'conta',
              builder: (_, __) =>
                  AccountDetailPage(accountId: 'a1', account: account),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        firebaseFirestoreProvider.overrideWithValue(firestore),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Excluir conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('início'), findsOneWidget);
    expect((await firestore.doc('users/u1/accounts/a1').get()).exists, isFalse);
    expect(tester.takeException(), isNull);
  });
}
