// lib/features/fixed_bills/domain/fixed_bill.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../../core/utils/financial_period.dart';
import '../../transactions/domain/entities/transaction.dart';

/// Conta fixa: algo que se repete todo mês com um valor previsto,
/// como aluguel, internet ou salário (a aba "Contas" da planilha).
final class FixedBill extends Equatable {
  const FixedBill({
    required this.id,
    required this.name,
    required this.type,
    required this.expectedAmount,
    this.dueDay,
    this.categoryId,
    this.accountId,
    this.active = true,
  });

  final String id;
  final String name;

  /// Receita (ex.: salário) ou despesa (ex.: aluguel).
  final TransactionType type;

  /// Valor previsto por mês, em centavos ("valor base" da planilha).
  final int expectedAmount;

  /// Dia do vencimento (1 a 31). Nulo quando não há dia certo.
  final int? dueDay;

  /// Categoria usada nos lançamentos desta conta.
  final String? categoryId;

  /// Conta bancária sugerida ao pagar.
  final String? accountId;

  /// Contas inativas não aparecem no mês nem entram no previsto.
  final bool active;

  bool get isIncome => type == TransactionType.income;

  /// Data de vencimento dentro do período de [month].
  ///
  /// Com início no dia 25, uma conta que vence dia 10 no período de
  /// janeiro (25/12 a 24/01) vence em 10/01; uma que vence dia 28 vence
  /// em 28/12.
  DateTime? dueDateIn(DateTime month, int startDay) {
    final day = dueDay;
    if (day == null) return null;
    final periodStart = FinancialPeriod.start(month, startDay);
    var year = periodStart.year;
    var m = periodStart.month;
    if (day < periodStart.day) {
      m += 1;
      if (m > 12) {
        m = 1;
        year += 1;
      }
    }
    final lastDay = DateTime(year, m + 1, 0).day;
    return DateTime(year, m, day > lastDay ? lastDay : day);
  }

  FixedBill copyWith({
    String? id,
    String? name,
    TransactionType? type,
    int? expectedAmount,
    int? dueDay,
    String? categoryId,
    String? accountId,
    bool? active,
  }) {
    return FixedBill(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      expectedAmount: expectedAmount ?? this.expectedAmount,
      dueDay: dueDay ?? this.dueDay,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      active: active ?? this.active,
    );
  }

  factory FixedBill.fromMap(String id, Map<String, dynamic> d) {
    return FixedBill(
      id: id,
      name: d['name'] as String? ?? '',
      type: d['type'] == TransactionType.income.name
          ? TransactionType.income
          : TransactionType.expense,
      expectedAmount: (d['expectedAmount'] as num?)?.toInt() ?? 0,
      dueDay: (d['dueDay'] as num?)?.toInt(),
      categoryId: d['categoryId'] as String?,
      accountId: d['accountId'] as String?,
      active: d['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'expectedAmount': expectedAmount,
        'dueDay': dueDay,
        'categoryId': categoryId,
        'accountId': accountId,
        'active': active,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  @override
  List<Object?> get props =>
      [id, name, type, expectedAmount, dueDay, categoryId, accountId, active];
}
