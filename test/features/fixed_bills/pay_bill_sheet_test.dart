import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/accounts/presentation/providers/account_providers.dart';
import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill.dart';
import 'package:controle_financeiro/features/fixed_bills/presentation/widgets/pay_bill_sheet.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:controle_financeiro/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:controle_financeiro/shared/providers/firebase_providers.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements TransactionRepository {}

void main() {
  final tx = Transaction(
    id: '1',
    userId: 'u',
    type: TransactionType.income,
    amount: 1,
    date: DateTime(2026),
    description: '',
    accountId: 'a',
    createdAt: DateTime(2026),
  );
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(tx);
  });

  testWidgets('lançar conta fixa fecha a tela depois de salvar',
      (tester) async {
    final repo = _Repo();
    // O Firestore responde depois de alguns quadros, não na hora.
    when(() => repo.createTransaction(any())).thenAnswer((_) =>
        Future.delayed(const Duration(seconds: 1), () => Right(tx)));

    await tester.pumpWidget(ProviderScope(
      overrides: [
        transactionRepositoryProvider.overrideWithValue(repo),
        currentUserIdProvider.overrideWithValue('u'),
        watchAccountsProvider.overrideWith((ref) => Stream.value([
              Account(
                id: 'a',
                userId: 'u',
                name: 'Conta',
                type: AccountType.checking,
                balance: 0,
                colorHex: '#1565C0',
                iconCodePoint: 1,
                iconFontFamily: 'MaterialIcons',
                includeInTotal: true,
                createdAt: DateTime(2026),
              ),
            ])),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPayBillSheet(
                context,
                bill: const FixedBill(
                  id: 'b',
                  name: 'Salário',
                  type: TransactionType.income,
                  expectedAmount: 100,
                ),
                suggestedDate: DateTime(2026, 12, 24),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Conta bancária'), findsNothing);
    verify(() => repo.createTransaction(any())).called(1);
  });
}
