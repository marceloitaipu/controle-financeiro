// lib/features/transactions/data/models/transaction_model.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

import '../../../categories/domain/entities/subcategory.dart';
import '../../domain/entities/transaction.dart';

final class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.date,
    required this.description,
    required this.accountId,
    this.destinationAccountId,
    this.categoryId,
    this.subcategoryId,
    this.creditCardId,
    required this.status,
    required this.recurrence,
    this.recurrenceGroupId,
    required this.isInstallment,
    this.installmentNumber,
    this.totalInstallments,
    this.notes,
    required this.attachmentUrls,
    required this.createdAt,
    this.updatedAt,
    this.balanceApplied = true,
    this.fixedBillId,
    this.autoComplete = false,
  });

  final String id;
  final String userId;
  final TransactionType type;
  final int amount;
  final DateTime date;
  final String description;
  final String accountId;
  final String? destinationAccountId;
  final String? categoryId;
  final String? subcategoryId;
  final String? creditCardId;
  final TransactionStatus status;
  final RecurrenceType recurrence;
  final String? recurrenceGroupId;
  final bool isInstallment;
  final int? installmentNumber;
  final int? totalInstallments;
  final String? notes;
  final List<String> attachmentUrls;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Ver [Transaction.balanceApplied].
  final bool balanceApplied;
  final String? fixedBillId;

  /// Ver [Transaction.autoComplete].
  final bool autoComplete;

  /// Cópia com [balanceApplied] trocado (usada pela camada de dados).
  TransactionModel withBalanceApplied(bool value) =>
      TransactionModel.fromEntity(toEntity().copyWith(balanceApplied: value));

  factory TransactionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return TransactionModel(
      id: doc.id,
      userId: d['userId'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == d['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: d['amount'] as int,
      date: (d['date'] as Timestamp).toDate(),
      description: d['description'] as String,
      accountId: d['accountId'] as String,
      destinationAccountId: d['destinationAccountId'] as String?,
      categoryId: d['categoryId'] as String?,
      // Um app antigo pode ter trocado a categoria sem conhecer este campo.
      subcategoryId: Subcategory.checked(
        d['subcategoryId'] as String?,
        d['categoryId'] as String?,
      ),
      creditCardId: d['creditCardId'] as String?,
      status: TransactionStatus.values.firstWhere(
        (e) => e.name == d['status'],
        orElse: () => TransactionStatus.completed,
      ),
      recurrence: RecurrenceType.values.firstWhere(
        (e) => e.name == d['recurrence'],
        orElse: () => RecurrenceType.none,
      ),
      recurrenceGroupId: d['recurrenceGroupId'] as String?,
      isInstallment: d['isInstallment'] as bool? ?? false,
      installmentNumber: d['installmentNumber'] as int?,
      totalInstallments: d['totalInstallments'] as int?,
      notes: d['notes'] as String?,
      attachmentUrls: List<String>.from(d['attachmentUrls'] as List? ?? []),
      // Nulo até o servidor confirmar a gravação.
      createdAt:
          (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: d['updatedAt'] != null
          ? (d['updatedAt'] as Timestamp).toDate()
          : null,
      balanceApplied: d['balanceApplied'] as bool? ?? true,
      fixedBillId: d['fixedBillId'] as String?,
      autoComplete: d['autoComplete'] as bool? ?? false,
    );
  }

  factory TransactionModel.fromEntity(Transaction e) => TransactionModel(
        id: e.id,
        userId: e.userId,
        type: e.type,
        amount: e.amount,
        date: e.date,
        description: e.description,
        accountId: e.accountId,
        destinationAccountId: e.destinationAccountId,
        categoryId: e.categoryId,
        subcategoryId: e.subcategoryId,
        creditCardId: e.creditCardId,
        status: e.status,
        recurrence: e.recurrence,
        recurrenceGroupId: e.recurrenceGroupId,
        isInstallment: e.isInstallment,
        installmentNumber: e.installmentNumber,
        totalInstallments: e.totalInstallments,
        notes: e.notes,
        attachmentUrls: e.attachmentUrls,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
        balanceApplied: e.balanceApplied,
        fixedBillId: e.fixedBillId,
        autoComplete: e.autoComplete,
      );

  /// Campos que [toFirestore] omite quando estão vazios.
  static const optionalFields = [
    'destinationAccountId',
    'categoryId',
    'subcategoryId',
    'creditCardId',
    'recurrenceGroupId',
    'installmentNumber',
    'totalInstallments',
    'notes',
    'fixedBillId',
    'autoComplete',
  ];

  Map<String, dynamic> toFirestore({bool isCreate = false}) => {
        'userId': userId,
        'type': type.name,
        'amount': amount,
        // Sem frações de segundo: os períodos terminam às 23:59:59, e um
        // lançamento feito no último segundo ficaria fora de todos eles.
        'date': Timestamp.fromDate(DateTime(
          date.year,
          date.month,
          date.day,
          date.hour,
          date.minute,
          date.second,
        )),
        'description': description,
        'accountId': accountId,
        if (destinationAccountId != null)
          'destinationAccountId': destinationAccountId,
        if (categoryId != null) 'categoryId': categoryId,
        if (Subcategory.checked(subcategoryId, categoryId) != null)
          'subcategoryId': subcategoryId,
        if (creditCardId != null) 'creditCardId': creditCardId,
        'status': status.name,
        'recurrence': recurrence.name,
        if (recurrenceGroupId != null) 'recurrenceGroupId': recurrenceGroupId,
        'isInstallment': isInstallment,
        if (installmentNumber != null) 'installmentNumber': installmentNumber,
        if (totalInstallments != null) 'totalInstallments': totalInstallments,
        if (notes != null) 'notes': notes,
        'attachmentUrls': attachmentUrls,
        'createdAt': isCreate
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(createdAt),
        if (!isCreate) 'updatedAt': FieldValue.serverTimestamp(),
        'balanceApplied': balanceApplied,
        if (fixedBillId != null) 'fixedBillId': fixedBillId,
        if (autoComplete) 'autoComplete': true,
      };

  Transaction toEntity() => Transaction(
        id: id,
        userId: userId,
        type: type,
        amount: amount,
        date: date,
        description: description,
        accountId: accountId,
        destinationAccountId: destinationAccountId,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        creditCardId: creditCardId,
        status: status,
        recurrence: recurrence,
        recurrenceGroupId: recurrenceGroupId,
        isInstallment: isInstallment,
        installmentNumber: installmentNumber,
        totalInstallments: totalInstallments,
        notes: notes,
        attachmentUrls: attachmentUrls,
        createdAt: createdAt,
        updatedAt: updatedAt,
        balanceApplied: balanceApplied,
        fixedBillId: fixedBillId,
        autoComplete: autoComplete,
      );
}
