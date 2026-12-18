// lib/features/transactions/data/datasources/transaction_remote_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../models/transaction_model.dart';

abstract interface class TransactionRemoteDataSource {
  Stream<List<TransactionModel>> watchTransactions(
    String userId, {
    TransactionFilter? filter,
  });

  Future<TransactionModel> getTransactionById(String userId, String id);

  /// Cria a transação e aplica o delta no saldo da conta — tudo em batch.
  Future<TransactionModel> createTransaction(TransactionModel model);

  /// Cria múltiplas transações atomicamente em um único WriteBatch.
  /// Ideal para parcelas de cartão de crédito — garante que todas ou nenhuma
  /// seja persistida.
  Future<List<TransactionModel>> createTransactionsBatch(
    List<TransactionModel> models,
  );

  /// Atualiza a transação e reajusta saldos — tudo em batch.
  Future<TransactionModel> updateTransaction(
    TransactionModel model,
    TransactionModel oldModel,
  );

  /// Remove a transação e reverte saldo — tudo em batch.
  Future<void> deleteTransaction(TransactionModel model);

  Future<int> sumAmount(
    String userId, {
    required DateTime startDate,
    required DateTime endDate,
    required TransactionType type,
  });
}

final class TransactionRemoteDataSourceImpl
    implements TransactionRemoteDataSource {
  TransactionRemoteDataSourceImpl({required this.firestore});

  final FirebaseFirestore firestore;

  CollectionReference<Map<String, dynamic>> _txCol(String userId) =>
      firestore.collection('users').doc(userId).collection('transactions');

  DocumentReference<Map<String, dynamic>> _accountRef(
    String userId,
    String accountId,
  ) =>
      firestore
          .collection('users')
          .doc(userId)
          .collection('accounts')
          .doc(accountId);

  @override
  Stream<List<TransactionModel>> watchTransactions(
    String userId, {
    TransactionFilter? filter,
  }) {
    Query<Map<String, dynamic>> q = _txCol(userId);

    if (filter != null) {
      if (filter.startDate != null) {
        q = q.where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(filter.startDate!));
      }
      if (filter.endDate != null) {
        q = q.where('date',
            isLessThanOrEqualTo: Timestamp.fromDate(filter.endDate!));
      }
      if (filter.type != null) {
        q = q.where('type', isEqualTo: filter.type!.name);
      }
      if (filter.accountId != null) {
        q = q.where('accountId', isEqualTo: filter.accountId);
      }
      if (filter.categoryId != null) {
        q = q.where('categoryId', isEqualTo: filter.categoryId);
      }
      if (filter.status != null) {
        q = q.where('status', isEqualTo: filter.status!.name);
      }
      if (filter.creditCardId != null) {
        q = q.where('creditCardId', isEqualTo: filter.creditCardId);
      }
    }

    return q
        .orderBy('date', descending: true)
        .limit(filter?.limit ?? 50)
        .snapshots()
        .map((s) => s.docs.map(TransactionModel.fromFirestore).toList());
  }

  @override
  Future<TransactionModel> getTransactionById(
    String userId,
    String id,
  ) async {
    try {
      final doc = await _txCol(userId).doc(id).get();
      if (!doc.exists) {
        throw const NotFoundException('Transação não encontrada.');
      }
      return TransactionModel.fromFirestore(doc);
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.error('TransactionDS.getById', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<TransactionModel> createTransaction(TransactionModel model) async {
    try {
      final ref = model.id.isEmpty
          ? _txCol(model.userId).doc()
          : _txCol(model.userId).doc(model.id);
      final withId = model.id.isEmpty
          ? TransactionModel.fromEntity(model.toEntity().copyWith(id: ref.id))
          : model;
      final toSave = withId.withBalanceApplied(_countsForBalance(withId));

      final batch = firestore.batch();
      batch.set(ref, toSave.toFirestore(isCreate: true));
      _applyBalanceChanges(
        batch,
        model.userId,
        _balanceEffect(toSave, applied: toSave.balanceApplied),
      );

      await batch.commit();
      return toSave;
    } catch (e, st) {
      AppLogger.error('TransactionDS.create', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<List<TransactionModel>> createTransactionsBatch(
    List<TransactionModel> models,
  ) async {
    try {
      final batch = firestore.batch();
      final savedModels = <TransactionModel>[];

      for (final model in models) {
        final ref = model.id.isEmpty
            ? _txCol(model.userId).doc()
            : _txCol(model.userId).doc(model.id);
        // Este método não mexe em saldos (usado para parcelas no cartão).
        final toSave = (model.id.isEmpty
                ? TransactionModel.fromEntity(
                    model.toEntity().copyWith(id: ref.id))
                : model)
            .withBalanceApplied(false);
        batch.set(ref, toSave.toFirestore(isCreate: true));
        savedModels.add(toSave);
      }

      await batch.commit();
      return savedModels;
    } catch (e, st) {
      AppLogger.error('TransactionDS.createBatch', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<TransactionModel> updateTransaction(
    TransactionModel model,
    TransactionModel oldModel,
  ) async {
    try {
      final toSave = model.withBalanceApplied(_countsForBalance(model));

      final batch = firestore.batch();
      batch.update(
        _txCol(model.userId).doc(model.id),
        toSave.toFirestore(),
      );

      // Desfaz o efeito antigo no saldo (se havia) e aplica o novo (se houver).
      final changes = _balanceEffect(oldModel, applied: oldModel.balanceApplied)
          .map((accountId, delta) => MapEntry(accountId, -delta));
      _balanceEffect(toSave, applied: toSave.balanceApplied)
          .forEach((accountId, delta) {
        changes[accountId] = (changes[accountId] ?? 0) + delta;
      });
      _applyBalanceChanges(batch, model.userId, changes);

      await batch.commit();
      return toSave;
    } catch (e, st) {
      AppLogger.error('TransactionDS.update', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<void> deleteTransaction(TransactionModel model) async {
    try {
      final batch = firestore.batch();
      batch.delete(_txCol(model.userId).doc(model.id));

      // Reverte o efeito no saldo, se a transação estava somada a ele.
      final changes = _balanceEffect(model, applied: model.balanceApplied)
          .map((accountId, delta) => MapEntry(accountId, -delta));
      _applyBalanceChanges(batch, model.userId, changes);

      await batch.commit();
    } catch (e, st) {
      AppLogger.error('TransactionDS.delete', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<int> sumAmount(
    String userId, {
    required DateTime startDate,
    required DateTime endDate,
    required TransactionType type,
  }) async {
    try {
      final snap = await _txCol(userId)
          .where('type', isEqualTo: type.name)
          .where('status', isEqualTo: TransactionStatus.completed.name)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();
      return snap.docs
          .map((d) => d.data()['amount'] as int? ?? 0)
          .fold<int>(0, (s, a) => s + a);
    } catch (e, st) {
      AppLogger.error('TransactionDS.sumAmount', e, st);
      throw const UnexpectedException();
    }
  }

  /// Só transações concluídas com conta (compras no cartão têm accountId
  /// vazio) mexem no saldo.
  bool _countsForBalance(TransactionModel model) =>
      model.accountId.isNotEmpty &&
      model.status == TransactionStatus.completed;

  /// Variação de saldo, por conta, que [model] causa quando [applied].
  /// Receita soma; despesa e origem de transferência subtraem; destino de
  /// transferência soma.
  Map<String, int> _balanceEffect(
    TransactionModel model, {
    required bool applied,
  }) {
    if (!applied || model.accountId.isEmpty) return {};
    final changes = <String, int>{
      model.accountId: switch (model.type) {
        TransactionType.income => model.amount,
        TransactionType.expense => -model.amount,
        TransactionType.transfer => -model.amount,
      },
    };
    final dest = model.destinationAccountId;
    if (model.type == TransactionType.transfer && dest != null) {
      changes[dest] = (changes[dest] ?? 0) + model.amount;
    }
    return changes;
  }

  /// Adiciona ao [batch] um incremento de saldo por conta com variação ≠ 0.
  void _applyBalanceChanges(
    WriteBatch batch,
    String userId,
    Map<String, int> changes,
  ) {
    changes.forEach((accountId, delta) {
      if (delta == 0) return;
      batch.update(
        _accountRef(userId, accountId),
        {'balance': FieldValue.increment(delta)},
      );
    });
  }
}
