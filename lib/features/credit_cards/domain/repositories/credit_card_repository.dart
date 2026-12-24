// lib/features/credit_cards/domain/repositories/credit_card_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/credit_card.dart';
import '../entities/invoice.dart';

abstract interface class CreditCardRepository {
  Stream<List<CreditCard>> watchCreditCards();
  Future<Either<Failure, CreditCard>> getCreditCardById(String id);
  Future<Either<Failure, CreditCard>> createCreditCard(CreditCard card);
  Future<Either<Failure, CreditCard>> updateCreditCard(CreditCard card);
  Future<Either<Failure, void>> deleteCreditCard(String id);

  /// Faturas gravadas do cartão (as que já foram pagas).
  Stream<List<Invoice>> watchInvoices(String cardId);

  /// Paga a [invoice] com a conta [paymentAccountId]: cria a saída na conta,
  /// ajusta o saldo e marca a fatura como paga, tudo em um só lote.
  Future<Either<Failure, void>> payInvoice({
    required Invoice invoice,
    required String paymentAccountId,
    required String description,
  });
}
