import 'package:controle_financeiro/features/accounts/presentation/providers/account_providers.dart';
import 'package:controle_financeiro/features/categories/presentation/providers/category_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:controle_financeiro/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:controle_financeiro/features/transactions/presentation/pages/transaction_form_page.dart';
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
    type: TransactionType.expense,
    amount: 150000,
    date: DateTime(2026, 12, 25),
    description: 'Escola',
    accountId: 'a',
    status: TransactionStatus.pending,
    createdAt: DateTime(2026, 12, 24),
  );
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(tx);
  });

  testWidgets('pendente pode ser marcada para virar paga na data',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _Repo();
    when(() => repo.updateTransaction(any(), any()))
        .thenAnswer((_) async => Right(tx));

    await tester.pumpWidget(ProviderScope(
      overrides: [
        transactionRepositoryProvider.overrideWithValue(repo),
        currentUserIdProvider.overrideWithValue('u'),
        watchCategoriesProvider.overrideWith((ref, _) => Stream.value([])),
        watchAccountsProvider.overrideWith((ref) => Stream.value([])),
      ],
      child: MaterialApp(home: TransactionFormPage(transaction: tx)),
    ));
    await tester.pump();

    final option = find.text('Marcar como paga na data');
    await tester.tap(find.text('Pago'));
    await tester.pumpAndSettle();
    expect(option, findsNothing);
    await tester.tap(find.text('Pendente'));
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final saved = verify(() => repo.updateTransaction(captureAny(), any()))
        .captured
        .single as Transaction;
    expect(saved.autoComplete, isTrue);
    expect(saved.status, TransactionStatus.pending);
  });
}
