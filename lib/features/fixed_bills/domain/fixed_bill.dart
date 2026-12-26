// lib/features/fixed_bills/domain/fixed_bill.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../../core/utils/financial_period.dart';
import '../../categories/domain/entities/subcategory.dart';
import '../../transactions/domain/entities/transaction.dart';

/// Como a conta é paga.
enum BillPayment {
  manual('Pago manualmente'),
  autoDebit('Débito automático'),
  scheduled('Programada no banco');

  const BillPayment(this.label);

  final String label;

  /// O banco paga sozinho no vencimento, e o app lança o pagamento.
  bool get isAutomatic => this != manual;
}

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
    this.subcategoryId,
    this.accountId,
    this.active = true,
    this.startMonth,
    this.endMonth,
    this.payment = BillPayment.manual,
    this.autoFrom,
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

  /// Subcategoria de [categoryId] usada nos lançamentos (opcional).
  final String? subcategoryId;

  /// Conta bancária sugerida ao pagar.
  final String? accountId;

  /// Contas inativas não aparecem no mês nem entram no previsto.
  final bool active;

  /// Primeiro mês financeiro em que a conta vale. Nulo: desde sempre.
  /// Guarda só ano e mês (dia 1).
  final DateTime? startMonth;

  /// Último mês financeiro em que a conta vale, inclusive. Nulo: sem fim.
  /// Útil para parcelamentos.
  final DateTime? endMonth;

  /// Manual, débito automático ou programada no banco.
  final BillPayment payment;

  /// Primeiro vencimento que o app ainda pode lançar sozinho.
  ///
  /// Avança a cada vencimento tratado, então um lançamento apagado não volta
  /// e vencimentos anteriores à escolha do débito automático não são
  /// lançados. Nulo: o app ainda não começou a acompanhar a conta.
  final DateTime? autoFrom;

  bool get isIncome => type == TransactionType.income;

  /// Texto do botão de lançamento.
  String get payAction {
    if (isIncome) return 'Receber';
    return payment.isAutomatic ? 'Confirmar' : 'Pagar';
  }

  /// Se a conta está ativa e vale no período de [month].
  bool appliesTo(DateTime month) {
    if (!active) return false;
    final m = _ym(month);
    final start = startMonth, end = endMonth;
    if (start != null && m < _ym(start)) return false;
    if (end != null && m > _ym(end)) return false;
    return true;
  }

  /// Vencimentos que o app deve lançar sozinho até [today], do mais antigo
  /// ao mais novo, com o mês financeiro de cada um.
  List<({DateTime month, DateTime due})> automaticDues(
    DateTime today,
    int startDay,
  ) {
    final from = autoFrom;
    if (from == null || isIncome || !payment.isAutomatic) return const [];
    final last = FinancialPeriod.monthOf(today, startDay);
    final dues = <({DateTime month, DateTime due})>[];
    for (var m = FinancialPeriod.monthOf(from, startDay);
        !m.isAfter(last);
        m = DateTime(m.year, m.month + 1)) {
      final due = dueDateIn(m, startDay);
      if (due == null || !appliesTo(m)) continue;
      if (due.isBefore(from) || due.isAfter(today)) continue;
      dues.add((month: m, due: due));
    }
    return dues;
  }

  static int _ym(DateTime d) => d.year * 100 + d.month;

  static DateTime? _fromYm(Object? v) {
    if (v is! num) return null;
    final n = v.toInt();
    final month = n % 100;
    if (month < 1 || month > 12) return null;
    return DateTime(n ~/ 100, month);
  }

  /// Data de vencimento dentro do período de [month].
  ///
  /// Com início no dia 25, uma conta que vence dia 10 no período de
  /// dezembro (25/12 a 24/01) vence em 10/01; uma que vence dia 28 vence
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
    String? subcategoryId,
    String? accountId,
    bool? active,
    DateTime? startMonth,
    DateTime? endMonth,
    BillPayment? payment,
    DateTime? autoFrom,
  }) {
    return FixedBill(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      expectedAmount: expectedAmount ?? this.expectedAmount,
      dueDay: dueDay ?? this.dueDay,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      accountId: accountId ?? this.accountId,
      active: active ?? this.active,
      startMonth: startMonth ?? this.startMonth,
      endMonth: endMonth ?? this.endMonth,
      payment: payment ?? this.payment,
      autoFrom: autoFrom ?? this.autoFrom,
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
      subcategoryId: Subcategory.checked(
        d['subcategoryId'] as String?,
        d['categoryId'] as String?,
      ),
      accountId: d['accountId'] as String?,
      active: d['active'] as bool? ?? true,
      startMonth: _fromYm(d['startMonth']),
      endMonth: _fromYm(d['endMonth']),
      payment:
          BillPayment.values.asNameMap()[d['payment']] ?? BillPayment.manual,
      autoFrom: (d['autoFrom'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'expectedAmount': expectedAmount,
        'dueDay': dueDay,
        'categoryId': categoryId,
        'subcategoryId': Subcategory.checked(subcategoryId, categoryId),
        'accountId': accountId,
        'active': active,
        // Ano e mês como número (ex.: 202701), ou nulo.
        'startMonth': startMonth == null ? null : _ym(startMonth!),
        'endMonth': endMonth == null ? null : _ym(endMonth!),
        'payment': payment.name,
        if (autoFrom != null) 'autoFrom': Timestamp.fromDate(autoFrom!),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        expectedAmount,
        dueDay,
        categoryId,
        subcategoryId,
        accountId,
        active,
        startMonth,
        endMonth,
        payment,
        autoFrom,
      ];
}
