// lib/features/transactions/data/datasources/transaction_remote_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/firestore_helper.dart';
import '../../../categories/domain/entities/subcategory.dart';
import '../../../credit_cards/domain/invoice_payment.dart';
import '../../../fixed_bills/data/fixed_bill_datasource.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../models/transaction_model.dart';

abstract interface class TransactionRemoteDataSource {
  Stream<List<TransactionModel>> watchTransactions(
    String userId, {
    TransactionFilter? filter,
  });

  /// Transação [id] em tempo real; emite null quando ela não existe.
  Stream<TransactionModel?> watchTransaction(String userId, String id);

  /// Cria a transação e aplica o delta no saldo da conta — tudo em batch.
  Future<TransactionModel> createTransaction(TransactionModel model);

  /// Cria múltiplas transações atomicamente em um único WriteBatch.
  /// Ideal para parcelas de cartão de crédito — garante que todas ou nenhuma
  /// seja persistida.
  Future<List<TransactionModel>> createTransactionsBatch(
    List<TransactionModel> models,
  );

  /// Atualiza a transação e reajusta saldos — tudo em batch.
  ///
  /// O efeito antigo no saldo é o do documento gravado; [oldModel] só vale
  /// se ele não puder ser lido.
  Future<TransactionModel> updateTransaction(
    TransactionModel model,
    TransactionModel oldModel,
  );

  /// Remove a transação e reverte saldo — tudo em batch.
  Future<void> deleteTransaction(TransactionModel model);

  /// Pendentes que o app deve marcar como pagas na data.
  Stream<List<TransactionModel>> watchAutoComplete(String userId);

  /// Marca a pendente [id] como paga e desconta do saldo, se a data dela já
  /// chegou em relação a [today]. Retorna se marcou.
  ///
  /// Relê o documento no servidor, então dois aparelhos abertos ao mesmo
  /// tempo não descontam duas vezes. Falha sem conexão.
  Future<bool> completeIfDue(String userId, String id, DateTime today);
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
    final f = filter ?? const TransactionFilter();
    final start = f.startDate, end = f.endDate, limit = f.limit;
    final sub = f.subcategoryId;

    Query<Map<String, dynamic>> q = _txCol(userId);
    if (f.type != null) q = q.where('type', isEqualTo: f.type!.name);
    if (f.categoryId != null) {
      q = q.where('categoryId', isEqualTo: f.categoryId);
    }
    if (f.status != null) q = q.where('status', isEqualTo: f.status!.name);
    if (f.creditCardId != null) {
      q = q.where('creditCardId', isEqualTo: f.creditCardId);
    }
    if (f.accountId != null) {
      // Inclui as transferências recebidas pela conta.
      q = q.where(Filter.or(
        Filter('accountId', isEqualTo: f.accountId),
        Filter('destinationAccountId', isEqualTo: f.accountId),
      ));
    }

    final hasEquality = f.type != null ||
        f.categoryId != null ||
        sub != null ||
        f.status != null ||
        f.creditCardId != null ||
        f.accountId != null;

    if (hasEquality) {
      // Igualdade junto com data exigiria um índice composto para cada
      // combinação de filtros. Data, ordem e limite são aplicados aqui.
      return q.snapshots().map((s) {
        final list = s.docs
            .map(TransactionModel.fromFirestore)
            .where((t) =>
                (sub == null ||
                    t.subcategoryId == (sub == Subcategory.none ? null : sub)) &&
                (start == null || !t.date.isBefore(start)) &&
                (end == null || !t.date.isAfter(end)))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        return limit == null ? list : list.take(limit).toList();
      });
    }

    if (start != null) {
      q = q.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start));
    }
    if (end != null) {
      q = q.where('date', isLessThanOrEqualTo: Timestamp.fromDate(end));
    }
    q = q.orderBy('date', descending: true);
    if (limit != null) q = q.limit(limit);
    return q
        .snapshots()
        .map((s) => s.docs.map(TransactionModel.fromFirestore).toList());
  }

  @override
  Stream<TransactionModel?> watchTransaction(String userId, String id) =>
      _txCol(userId).doc(id).snapshots().map(
            (d) => d.exists ? TransactionModel.fromFirestore(d) : null,
          );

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

      // Avisa o lançamento automático de que a conta fixa foi paga à mão.
      final billId = toSave.fixedBillId;
      if (billId != null) {
        final bill = firestore
            .collection('users')
            .doc(model.userId)
            .collection('fixed_bills')
            .doc(billId);
        if ((await _readOrNull(bill))?.exists ?? false) {
          batch.update(bill, {
            FixedBillDataSource.manualPaymentsField: FieldValue.increment(1),
          });
        }
      }

      await confirmOrQueue(batch.commit());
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

      await confirmOrQueue(batch.commit());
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
      final ref = _txCol(model.userId).doc(model.id);
      final snap = await _readOrNull(ref);
      final old = snap != null && snap.exists
          ? TransactionModel.fromFirestore(snap)
          : oldModel;

      // Lançamento importado da planilha: concluído, mas fora do saldo.
      // Editar não pode fazê-lo entrar no saldo.
      final outsideBalance = old.accountId.isNotEmpty &&
          old.status == TransactionStatus.completed &&
          !old.balanceApplied;
      final toSave = model
          .withBalanceApplied(_countsForBalance(model) && !outsideBalance);

      final batch = firestore.batch();
      batch.update(
        ref,
        clearMissing(toSave.toFirestore(), TransactionModel.optionalFields),
      );

      // Desfaz o efeito antigo no saldo (se havia) e aplica o novo (se houver).
      final changes = _balanceEffect(old, applied: old.balanceApplied)
          .map((accountId, delta) => MapEntry(accountId, -delta));
      _balanceEffect(toSave, applied: toSave.balanceApplied)
          .forEach((accountId, delta) {
        changes[accountId] = (changes[accountId] ?? 0) + delta;
      });
      _applyBalanceChanges(
        batch,
        model.userId,
        await _onlyExistingAccounts(model.userId, changes),
      );

      await confirmOrQueue(batch.commit());
      return toSave;
    } catch (e, st) {
      AppLogger.error('TransactionDS.update', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<void> deleteTransaction(TransactionModel model) async {
    try {
      final ref = _txCol(model.userId).doc(model.id);
      final snap = await _readOrNull(ref);
      // Já apagada (ex.: em outro aparelho): o saldo já foi revertido.
      if (snap != null && !snap.exists) return;
      final old = snap == null ? model : TransactionModel.fromFirestore(snap);

      final batch = firestore.batch();
      batch.delete(ref);

      // Apagar o pagamento de uma fatura reabre a fatura.
      final invoice = InvoicePayment.parse(model.id);
      if (invoice != null) {
        batch.delete(firestore
            .collection('users')
            .doc(model.userId)
            .collection('credit_cards')
            .doc(invoice.cardId)
            .collection('invoices')
            .doc(invoice.yearMonth));
      }

      // Reverte o efeito no saldo, se a transação estava somada a ele.
      final changes = _balanceEffect(old, applied: old.balanceApplied)
          .map((accountId, delta) => MapEntry(accountId, -delta));
      _applyBalanceChanges(
        batch,
        model.userId,
        await _onlyExistingAccounts(model.userId, changes),
      );

      await confirmOrQueue(batch.commit());
    } catch (e, st) {
      AppLogger.error('TransactionDS.delete', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Stream<List<TransactionModel>> watchAutoComplete(String userId) =>
      _txCol(userId).where('autoComplete', isEqualTo: true).snapshots().map(
            (s) => s.docs
                .map(TransactionModel.fromFirestore)
                .where((t) => t.status == TransactionStatus.pending)
                .toList(),
          );

  @override
  Future<bool> completeIfDue(String userId, String id, DateTime today) {
    final ref = _txCol(userId).doc(id);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    return firestore.runTransaction((t) async {
      final snap = await t.get(ref);
      if (!snap.exists) return false;
      final old = TransactionModel.fromFirestore(snap);
      if (!old.autoComplete ||
          old.status != TransactionStatus.pending ||
          !old.date.isBefore(tomorrow)) {
        return false;
      }

      // Pendentes antigas (sem o campo) já estavam somadas ao saldo.
      final changes = old.balanceApplied
          ? const <String, int>{}
          : _balanceEffect(old, applied: true);
      for (final accountId in changes.keys) {
        // Sem a conta não há de onde descontar: continua pendente.
        final account = await t.get(_accountRef(userId, accountId));
        if (!account.exists) return false;
      }

      t.update(ref, {
        'status': TransactionStatus.completed.name,
        'balanceApplied': old.accountId.isNotEmpty,
        // Se a pessoa voltar para pendente, o app não insiste.
        'autoComplete': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      changes.forEach((accountId, delta) => t.update(
            _accountRef(userId, accountId),
            {'balance': FieldValue.increment(delta)},
          ));
      return true;
    });
  }

  /// Lê [ref], ou null quando não dá para saber (sem conexão e sem cache).
  Future<DocumentSnapshot<Map<String, dynamic>>?> _readOrNull(
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    try {
      return await ref.get();
    } on FirebaseException {
      return null;
    }
  }

  /// Tira de [changes] as contas já excluídas: atualizar um documento que
  /// não existe derrubaria o lote inteiro.
  Future<Map<String, int>> _onlyExistingAccounts(
    String userId,
    Map<String, int> changes,
  ) async {
    final result = <String, int>{};
    for (final MapEntry(key: id, value: delta) in changes.entries) {
      if (delta == 0) continue;
      final snap = await _readOrNull(_accountRef(userId, id));
      if (snap == null || snap.exists) result[id] = delta;
    }
    return result;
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
