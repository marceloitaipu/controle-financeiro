// lib/features/fixed_bills/data/fixed_bill_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

import '../../transactions/data/models/transaction_model.dart';
import '../../transactions/domain/entities/transaction.dart';
import '../domain/fixed_bill.dart';

/// Acesso ao Firestore para contas fixas (`users/{uid}/fixed_bills`).
final class FixedBillDataSource {
  FixedBillDataSource(this.firestore, this.userId);

  final FirebaseFirestore firestore;
  final String userId;

  DocumentReference<Map<String, dynamic>> get _user =>
      firestore.collection('users').doc(userId);

  CollectionReference<Map<String, dynamic>> get _bills =>
      _user.collection('fixed_bills');

  Stream<List<FixedBill>> watchBills() {
    return _bills.orderBy('name').snapshots().map(
          (s) => s.docs.map((d) => FixedBill.fromMap(d.id, d.data())).toList(),
        );
  }

  /// Cria (id vazio) ou atualiza a conta. Retorna a conta com o id final.
  Future<FixedBill> save(FixedBill bill) async {
    final ref = bill.id.isEmpty ? _bills.doc() : _bills.doc(bill.id);
    final saved = bill.copyWith(id: ref.id);
    await ref.set(saved.toMap(), SetOptions(merge: true));
    return saved;
  }

  Future<void> delete(String id) => _bills.doc(id).delete();

  /// Lançamentos entre [start] e [end], atualizados em tempo real.
  ///
  /// Só filtra por data, então não precisa de índice composto.
  Stream<List<Transaction>> watchTransactionsBetween(
    DateTime start,
    DateTime end,
  ) {
    return _user
        .collection('transactions')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .snapshots()
        .map((s) => s.docs
            .map((d) => TransactionModel.fromFirestore(d).toEntity())
            .toList());
  }
}
