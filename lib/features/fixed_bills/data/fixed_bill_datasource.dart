// lib/features/fixed_bills/data/fixed_bill_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

import '../../../core/utils/financial_period.dart';
import '../../../core/utils/firestore_helper.dart';
import '../../transactions/data/models/transaction_model.dart';
import '../../transactions/domain/entities/transaction.dart';
import '../domain/fixed_bill.dart';

/// Acesso ao Firestore para contas fixas (`users/{uid}/fixed_bills`).
class FixedBillDataSource {
  FixedBillDataSource(this.firestore, this.userId);

  /// Quantos pagamentos da conta foram lançados à mão. Só serve para o
  /// lançamento automático perceber um pagamento feito ao mesmo tempo.
  static const manualPaymentsField = 'manualPayments';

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
  ///
  /// Quem salva acabou de rever a conta, então o lançamento automático vale
  /// de hoje em diante, sem voltar a vencimentos anteriores à mudança.
  Future<FixedBill> save(FixedBill bill) async {
    final ref = bill.id.isEmpty ? _bills.doc() : _bills.doc(bill.id);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final from = bill.autoFrom;
    final saved = bill.copyWith(
      id: ref.id,
      autoFrom: from != null && from.isAfter(today) ? from : today,
    );
    await confirmOrQueue(ref.set(saved.toMap(), SetOptions(merge: true)));
    return saved;
  }

  Future<void> delete(String id) =>
      confirmOrQueue(_bills.doc(id).delete());

  /// Começa a acompanhar os vencimentos da conta [id] a partir de [today].
  Future<void> startAutomatic(String id, DateTime today) {
    return firestore.runTransaction((t) async {
      final snap = await t.get(_bills.doc(id));
      if (!snap.exists || snap.data()?['autoFrom'] != null) return;
      t.update(snap.reference, {'autoFrom': Timestamp.fromDate(today)});
    });
  }

  /// Lança o pagamento de [bill] no vencimento [due] do período [month] e
  /// desconta do saldo. Retorna se lançou.
  ///
  /// Não lança se o período já tem um lançamento da conta, ou outro com o
  /// mesmo nome (feito à mão, sem vínculo). A conta é relida no servidor,
  /// então dois aparelhos não lançam duas vezes. Falha sem conexão.
  Future<bool> launchAutomatic(
    FixedBill bill, {
    required DateTime month,
    required DateTime due,
    required int startDay,
  }) async {
    const server = GetOptions(source: Source.server);
    final (start, end) = FinancialPeriod.range(month, startDay);
    // Lido antes da busca: se um pagamento feito à mão for gravado depois
    // dela, a contagem muda e a transação abaixo desiste.
    final before = await _bills.doc(bill.id).get(server);
    final inPeriod = await _transactionsBetween(start, end).get(server);
    final name = bill.name.trim().toLowerCase();
    final alreadyThere = inPeriod.docs
        .map((d) => TransactionModel.fromFirestore(d))
        .any((t) =>
            t.fixedBillId == bill.id ||
            (t.fixedBillId == null &&
                t.type == bill.type &&
                t.description.trim().toLowerCase() == name));

    // Sem conta bancária escolhida, só dá para saber qual é se houver uma.
    String? onlyAccountId;
    if (bill.accountId == null) {
      final accounts = await _user.collection('accounts').get(server);
      if (accounts.docs.length == 1) onlyAccountId = accounts.docs.single.id;
    }

    return firestore.runTransaction((t) async {
      final snap = await t.get(_bills.doc(bill.id));
      if (!snap.exists) return false;
      if (snap.data()![manualPaymentsField] !=
          before.data()?[manualPaymentsField]) {
        return false;
      }
      final now = FixedBill.fromMap(snap.id, snap.data()!);
      final from = now.autoFrom;
      // Mudou enquanto isso, ou outro aparelho já tratou este vencimento.
      if (from == null ||
          due.isBefore(from) ||
          !now.payment.isAutomatic ||
          !now.appliesTo(month) ||
          now.dueDateIn(month, startDay) != due) {
        return false;
      }
      final next = {
        'autoFrom': Timestamp.fromDate(
          DateTime(due.year, due.month, due.day + 1),
        ),
      };
      if (alreadyThere) {
        t.update(snap.reference, next);
        return false;
      }

      // Sem valor ou sem conta, fica para a pessoa confirmar na tela.
      final accountId = now.accountId ?? onlyAccountId;
      if (now.expectedAmount <= 0 || accountId == null) return false;
      final account =
          await t.get(_user.collection('accounts').doc(accountId));
      if (!account.exists) return false;

      final ref = _user.collection('transactions').doc();
      t.set(
        ref,
        TransactionModel.fromEntity(Transaction(
          id: ref.id,
          userId: userId,
          type: now.type,
          amount: now.expectedAmount,
          date: due,
          description: now.name,
          accountId: accountId,
          categoryId: now.categoryId,
          subcategoryId: now.subcategoryId,
          fixedBillId: now.id,
          createdAt: due,
        )).toFirestore(isCreate: true),
      );
      t.update(
        account.reference,
        {'balance': FieldValue.increment(-now.expectedAmount)},
      );
      t.update(snap.reference, next);
      return true;
    });
  }

  /// Lançamentos entre [start] e [end], atualizados em tempo real.
  ///
  /// Só filtra por data, então não precisa de índice composto.
  Stream<List<Transaction>> watchTransactionsBetween(
    DateTime start,
    DateTime end,
  ) {
    return _transactionsBetween(start, end)
        .snapshots()
        .map((s) => s.docs
            .map((d) => TransactionModel.fromFirestore(d).toEntity())
            .toList());
  }

  Query<Map<String, dynamic>> _transactionsBetween(
    DateTime start,
    DateTime end,
  ) =>
      _user
          .collection('transactions')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end));
}
