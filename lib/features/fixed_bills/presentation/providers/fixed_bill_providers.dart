// lib/features/fixed_bills/presentation/providers/fixed_bill_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../data/fixed_bill_datasource.dart';
import '../../domain/fixed_bill.dart';
import '../../domain/fixed_bill_summary.dart';

part 'fixed_bill_providers.g.dart';

@riverpod
FixedBillDataSource fixedBillDataSource(Ref ref) {
  return FixedBillDataSource(
    ref.watch(firebaseFirestoreProvider),
    ref.watch(currentUserIdProvider),
  );
}

/// Todas as contas fixas (ativas e inativas), por nome.
@riverpod
Stream<List<FixedBill>> watchFixedBills(Ref ref) {
  return ref.watch(fixedBillDataSourceProvider).watchBills();
}

/// Lançamentos do período financeiro de [month].
@riverpod
Stream<List<Transaction>> periodTransactions(Ref ref, DateTime month) {
  final (start, end) =
      FinancialPeriod.range(month, ref.watch(monthStartDayProvider));
  return ref
      .watch(fixedBillDataSourceProvider)
      .watchTransactionsBetween(start, end);
}

/// Previsto x pago das contas ativas no período de [month].
@riverpod
AsyncValue<List<BillStatus>> billStatusList(Ref ref, DateTime month) {
  final bills = ref.watch(watchFixedBillsProvider);
  final txs = ref.watch(periodTransactionsProvider(month));
  final startDay = ref.watch(monthStartDayProvider);
  if (bills.hasError) return AsyncError(bills.error!, bills.stackTrace!);
  if (txs.hasError) return AsyncError(txs.error!, txs.stackTrace!);
  final b = bills.value, t = txs.value;
  if (b == null || t == null) return const AsyncLoading();
  return AsyncData(billStatusFor(
    bills: b,
    transactions: t,
    month: month,
    startDay: startDay,
  ));
}

/// Lançamentos dos 12 períodos de [year].
@riverpod
Stream<List<Transaction>> yearTransactions(Ref ref, int year) {
  final startDay = ref.watch(monthStartDayProvider);
  final start = FinancialPeriod.start(DateTime(year, 1), startDay);
  final end = FinancialPeriod.end(DateTime(year, 12), startDay);
  return ref
      .watch(fixedBillDataSourceProvider)
      .watchTransactionsBetween(start, end);
}

/// Resumo anual: entradas, saídas, sobra e previsto x pago por conta.
@riverpod
AsyncValue<AnnualSummary> annualSummary(Ref ref, int year) {
  final bills = ref.watch(watchFixedBillsProvider);
  final txs = ref.watch(yearTransactionsProvider(year));
  final startDay = ref.watch(monthStartDayProvider);
  if (bills.hasError) return AsyncError(bills.error!, bills.stackTrace!);
  if (txs.hasError) return AsyncError(txs.error!, txs.stackTrace!);
  final b = bills.value, t = txs.value;
  if (b == null || t == null) return const AsyncLoading();
  return AsyncData(buildAnnualSummary(
    bills: b,
    transactions: t,
    year: year,
    startDay: startDay,
  ));
}
