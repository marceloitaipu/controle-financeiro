// lib/features/credit_cards/data/datasources/credit_card_remote_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/firestore_helper.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/invoice_payment.dart';
import '../models/credit_card_model.dart';
import '../models/invoice_model.dart';

abstract interface class CreditCardRemoteDataSource {
  Stream<List<CreditCardModel>> watchCreditCards(String userId);
  Future<CreditCardModel> getCreditCardById(String userId, String id);
  Future<CreditCardModel> createCreditCard(CreditCardModel model);
  Future<CreditCardModel> updateCreditCard(CreditCardModel model);
  Future<void> deleteCreditCard(String userId, String id);

  Stream<List<InvoiceModel>> watchInvoices(String userId, String cardId);

  /// Paga a fatura: saída da conta, saldo e fatura mudam juntos.
  Future<void> payInvoice({
    required String userId,
    required InvoiceModel invoice,
    required String paymentAccountId,
    required String description,
  });
}

final class CreditCardRemoteDataSourceImpl
    implements CreditCardRemoteDataSource {
  CreditCardRemoteDataSourceImpl({required this.firestore});

  final FirebaseFirestore firestore;

  CollectionReference<Map<String, dynamic>> _cardCol(String userId) =>
      firestore.collection('users').doc(userId).collection('credit_cards');

  CollectionReference<Map<String, dynamic>> _invoiceCol(
    String userId,
    String cardId,
  ) =>
      _cardCol(userId).doc(cardId).collection('invoices');

  @override
  Stream<List<CreditCardModel>> watchCreditCards(String userId) {
    return _cardCol(userId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        // Ordenar aqui dispensa um índice composto no Firestore.
        .map((s) => s.docs.map(CreditCardModel.fromFirestore).toList()
          ..sort((a, b) => a.name.compareTo(b.name)));
  }

  @override
  Future<CreditCardModel> getCreditCardById(
    String userId,
    String id,
  ) async {
    try {
      final doc = await _cardCol(userId).doc(id).get();
      if (!doc.exists) throw const NotFoundException('Cartão não encontrado.');
      return CreditCardModel.fromFirestore(doc);
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.error('CreditCardDS.getById', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<CreditCardModel> createCreditCard(CreditCardModel model) async {
    try {
      final ref = model.id.isEmpty
          ? _cardCol(model.userId).doc()
          : _cardCol(model.userId).doc(model.id);
      final toSave = model.id.isEmpty
          ? CreditCardModel.fromEntity(
              model.toEntity().copyWith(id: ref.id))
          : model;
      await confirmOrQueue(ref.set(toSave.toFirestore()));
      return toSave;
    } catch (e, st) {
      AppLogger.error('CreditCardDS.create', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<CreditCardModel> updateCreditCard(CreditCardModel model) async {
    try {
      await confirmOrQueue(_cardCol(model.userId).doc(model.id).update(
            clearMissing(model.toFirestore(), const ['paymentAccountId']),
          ));
      return model;
    } catch (e, st) {
      AppLogger.error('CreditCardDS.update', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<void> deleteCreditCard(String userId, String id) async {
    try {
      await confirmOrQueue(_cardCol(userId).doc(id).update({'isActive': false}));
    } catch (e, st) {
      AppLogger.error('CreditCardDS.delete', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Stream<List<InvoiceModel>> watchInvoices(
    String userId,
    String cardId,
  ) {
    return _invoiceCol(userId, cardId)
        .orderBy('yearMonth', descending: true)
        .snapshots()
        .map((s) => s.docs.map(InvoiceModel.fromFirestore).toList());
  }

  @override
  Future<void> payInvoice({
    required String userId,
    required InvoiceModel invoice,
    required String paymentAccountId,
    required String description,
  }) async {
    try {
      final invoiceRef =
          _invoiceCol(userId, invoice.creditCardId).doc(invoice.yearMonth);
      final user = firestore.collection('users').doc(userId);
      final now = DateTime.now();
      // As compras já contam como despesa no dia em que foram feitas. O
      // pagamento só tira o dinheiro da conta, por isso é transferência.
      final payment = TransactionModel.fromEntity(Transaction(
        id: InvoicePayment.id(invoice.creditCardId, invoice.yearMonth),
        userId: userId,
        type: TransactionType.transfer,
        amount: invoice.totalAmount,
        date: now,
        description: description,
        accountId: paymentAccountId,
        createdAt: now,
      ));

      // Transação, e não lote: dois aparelhos pagando ao mesmo tempo não
      // podem debitar a conta duas vezes.
      await onServer(() => firestore.runTransaction((tx) async {
        final saved = await tx.get(invoiceRef);
        if (saved.data()?['status'] == InvoiceStatus.paid.name) {
          throw const ConflictException('Esta fatura já foi paga.');
        }
        tx.set(
          user.collection('transactions').doc(payment.id),
          payment.toFirestore(isCreate: true),
        );
        tx.update(
          user.collection('accounts').doc(paymentAccountId),
          {'balance': FieldValue.increment(-invoice.totalAmount)},
        );
        tx.set(invoiceRef, {
          ...invoice.toFirestore(),
          'status': InvoiceStatus.paid.name,
          'paidAt': FieldValue.serverTimestamp(),
          'paymentTransactionId': payment.id,
          // Nomes exigidos pelas regras de segurança já publicadas.
          'month': invoice.yearMonth,
          'totalCents': invoice.totalAmount,
        });
      }));
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.error('CreditCardDS.payInvoice', e, st);
      throw const UnexpectedException();
    }
  }
}
