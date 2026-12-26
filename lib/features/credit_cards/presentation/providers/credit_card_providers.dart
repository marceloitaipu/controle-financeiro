// lib/features/credit_cards/presentation/providers/credit_card_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/firebase_providers.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../data/datasources/credit_card_remote_datasource.dart';
import '../../data/repositories/credit_card_repository_impl.dart';
import '../../domain/entities/credit_card.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/invoice_calculator.dart';
import '../../domain/repositories/credit_card_repository.dart';

part 'credit_card_providers.g.dart';

// ── Infra (keepAlive) ─────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
CreditCardRemoteDataSource creditCardRemoteDataSource(Ref ref) {
  return CreditCardRemoteDataSourceImpl(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
}

@Riverpod(keepAlive: true)
CreditCardRepository creditCardRepository(Ref ref) {
  return CreditCardRepositoryImpl(
    ref.watch(creditCardRemoteDataSourceProvider),
    ref.watch(currentUserIdProvider),
  );
}

// ── Streams ───────────────────────────────────────────────────────────────────

@riverpod
Stream<List<CreditCard>> watchCreditCards(Ref ref) {
  return ref.watch(creditCardRepositoryProvider).watchCreditCards();
}

/// Todas as compras de um cartão, em tempo real.
@riverpod
Stream<List<Transaction>> cardTransactions(Ref ref, String cardId) {
  return ref.watch(transactionRepositoryProvider).watchTransactions(
        filter: TransactionFilter(creditCardId: cardId, limit: null),
      );
}

/// Faturas gravadas (as pagas) de um cartão.
@riverpod
Stream<List<Invoice>> savedInvoices(Ref ref, String cardId) {
  return ref.watch(creditCardRepositoryProvider).watchInvoices(cardId);
}

/// Faturas de um cartão, calculadas a partir das compras.
@riverpod
AsyncValue<List<Invoice>> watchInvoices(Ref ref, String cardId) {
  final cards = ref.watch(watchCreditCardsProvider);
  final txs = ref.watch(cardTransactionsProvider(cardId));
  final saved = ref.watch(savedInvoicesProvider(cardId));
  for (final v in [cards, txs, saved]) {
    if (v.hasError) return AsyncError(v.error!, v.stackTrace!);
  }
  if (!cards.hasValue || !txs.hasValue || !saved.hasValue) {
    return const AsyncLoading();
  }
  final card = cards.requireValue.where((c) => c.id == cardId).firstOrNull;
  if (card == null) return const AsyncData([]);
  return AsyncData(buildInvoices(
    card: card,
    transactions: txs.requireValue,
    saved: saved.requireValue,
    now: DateTime.now(),
  ));
}

/// Compras que entram na fatura [yearMonth] ('YYYY-MM') do cartão.
@riverpod
AsyncValue<List<Transaction>> invoiceTransactions(
  Ref ref,
  String cardId,
  String yearMonth,
) {
  final closingDay = ref
      .watch(watchCreditCardsProvider)
      .value
      ?.where((c) => c.id == cardId)
      .firstOrNull
      ?.closingDay;
  final saved = ref.watch(savedInvoicesProvider(cardId)).value;
  if (closingDay == null || saved == null) return const AsyncLoading();
  return ref.watch(cardTransactionsProvider(cardId)).whenData((list) => list
      .where((t) =>
          isCardPurchase(t, cardId) &&
          invoiceMonthOf(t.date, closingDay, saved) == yearMonth)
      .toList());
}

// ── CRUD cartões ──────────────────────────────────────────────────────────────

/// Notifier para operações de criação, edição e exclusão de cartões.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
@Riverpod(keepAlive: true)
class CreditCardNotifier extends _$CreditCardNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> createCreditCard(CreditCard card) async {
    state = const AsyncLoading();
    final result =
        await ref.read(creditCardRepositoryProvider).createCreditCard(card);
    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }

  Future<bool> updateCreditCard(CreditCard card) async {
    state = const AsyncLoading();
    final result =
        await ref.read(creditCardRepositoryProvider).updateCreditCard(card);
    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }

  Future<bool> deleteCreditCard(String id) async {
    state = const AsyncLoading();
    final result =
        await ref.read(creditCardRepositoryProvider).deleteCreditCard(id);
    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }
}

// ── Compra no cartão ──────────────────────────────────────────────────────────

/// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
///
/// Cada parcela vira uma transação com [accountId] vazio; as faturas são
/// calculadas a partir delas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
@Riverpod(keepAlive: true)
class PurchaseNotifier extends _$PurchaseNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> createPurchase({
    required CreditCard card,
    required String description,
    required int totalAmountCents,
    required DateTime date,
    required String userId,
    String? categoryId,
    String? subcategoryId,
    int totalInstallments = 1,
    String? notes,
  }) async {
    state = const AsyncLoading();
    try {
      final txRepo = ref.read(transactionRepositoryProvider);

      final n = totalInstallments.clamp(1, 60);
      final baseAmount = totalAmountCents ~/ n;
      final now = DateTime.now();

      // ── 1. Constrói todas as transações de parcela em memória ──────────
      final transactions = <Transaction>[];
      for (var i = 0; i < n; i++) {
        final purchaseDate = addMonths(date, i);
        // Última parcela absorve o resto do arredondamento
        final installmentAmount =
            (i == n - 1) ? totalAmountCents - baseAmount * (n - 1) : baseAmount;

        transactions.add(Transaction(
          id: '',
          userId: userId,
          type: TransactionType.expense,
          amount: installmentAmount,
          description: n > 1 ? '$description (${i + 1}/$n)' : description,
          date: purchaseDate,
          accountId: '', // vazio = compra no cartão (sem débito em conta)
          creditCardId: card.id,
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          status: TransactionStatus.completed,
          recurrence: RecurrenceType.none,
          isInstallment: n > 1,
          installmentNumber: n > 1 ? i + 1 : null,
          totalInstallments: n > 1 ? n : null,
          notes: notes,
          createdAt: now,
        ));
      }

      // ── 2. Persiste TODAS as parcelas atomicamente ─────────────────────
      // Se qualquer uma falhar, nenhuma é criada — sem dados órfãos.
      final batchResult = await txRepo.createTransactionsBatch(transactions);
      if (batchResult.isLeft()) {
        final msg = batchResult.fold(
            (l) => l.message, (_) => 'Erro ao salvar compra.');
        state = AsyncError(msg, StackTrace.current);
        return false;
      }

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}

// ── Pagamento de fatura ───────────────────────────────────────────────────────

/// Notifier para pagamento de fatura de cartão de crédito.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
@Riverpod(keepAlive: true)
class PayInvoiceNotifier extends _$PayInvoiceNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> payInvoice({
    required Invoice invoice,
    required String paymentAccountId,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(creditCardRepositoryProvider).payInvoice(
          invoice: invoice,
          paymentAccountId: paymentAccountId,
          description:
              'Pagamento fatura ${_formatYearMonth(invoice.yearMonth)}',
        );
    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }

  String _formatYearMonth(String yearMonth) {
    final parts = yearMonth.split('-');
    if (parts.length != 2) return yearMonth;
    final month = int.tryParse(parts[1]) ?? 0;
    const months = [
      '',
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];
    return '${months[month]}/${parts[0]}';
  }
}
