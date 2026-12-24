// lib/features/credit_cards/data/repositories/credit_card_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/firestore_helper.dart';
import '../../domain/entities/credit_card.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/repositories/credit_card_repository.dart';
import '../datasources/credit_card_remote_datasource.dart';
import '../models/credit_card_model.dart';
import '../models/invoice_model.dart';

final class CreditCardRepositoryImpl
    with FirestoreExceptionMapper
    implements CreditCardRepository {
  CreditCardRepositoryImpl(this._ds, this._userId);

  final CreditCardRemoteDataSource _ds;
  final String _userId;

  @override
  Stream<List<CreditCard>> watchCreditCards() {
    return _ds
        .watchCreditCards(_userId)
        .map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Either<Failure, CreditCard>> getCreditCardById(String id) async {
    try {
      return Right((await _ds.getCreditCardById(_userId, id)).toEntity());
    } on AppException catch (e) {
      return Left(mapException(e));
    } catch (e, st) {
      return Left(mapUnexpected(e, st, 'CreditCardRepo.getById'));
    }
  }

  @override
  Future<Either<Failure, CreditCard>> createCreditCard(
    CreditCard card,
  ) async {
    try {
      final model = await _ds.createCreditCard(
        CreditCardModel.fromEntity(card),
      );
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(mapException(e));
    } catch (e, st) {
      return Left(mapUnexpected(e, st, 'CreditCardRepo.create'));
    }
  }

  @override
  Future<Either<Failure, CreditCard>> updateCreditCard(
    CreditCard card,
  ) async {
    try {
      final model = await _ds.updateCreditCard(
        CreditCardModel.fromEntity(card),
      );
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(mapException(e));
    } catch (e, st) {
      return Left(mapUnexpected(e, st, 'CreditCardRepo.update'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCreditCard(String id) async {
    try {
      await _ds.deleteCreditCard(_userId, id);
      return const Right(null);
    } on AppException catch (e) {
      return Left(mapException(e));
    } catch (e, st) {
      return Left(mapUnexpected(e, st, 'CreditCardRepo.delete'));
    }
  }

  @override
  Stream<List<Invoice>> watchInvoices(String cardId) {
    return _ds
        .watchInvoices(_userId, cardId)
        .map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Either<Failure, void>> payInvoice({
    required Invoice invoice,
    required String paymentAccountId,
    required String description,
  }) async {
    try {
      await _ds.payInvoice(
        userId: _userId,
        invoice: InvoiceModel.fromEntity(invoice),
        paymentAccountId: paymentAccountId,
        description: description,
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(mapException(e));
    } catch (e, st) {
      return Left(mapUnexpected(e, st, 'CreditCardRepo.payInvoice'));
    }
  }
}
