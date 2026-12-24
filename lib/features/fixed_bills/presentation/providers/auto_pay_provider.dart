// lib/features/fixed_bills/presentation/providers/auto_pay_provider.dart

import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import 'fixed_bill_providers.dart';

part 'auto_pay_provider.g.dart';

/// Dia de hoje (meia-noite). Muda sozinho na virada do dia e quando o app
/// volta para a tela em outro dia.
@Riverpod(keepAlive: true)
DateTime today(Ref ref) {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);

  final timer = Timer(
    tomorrow.difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  final lifecycle = AppLifecycleListener(onResume: () {
    if (!DateTime.now().isBefore(tomorrow)) ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);
  ref.onDispose(lifecycle.dispose);
  return day;
}

/// Pendentes marcadas para virar pagas na data.
@riverpod
Stream<List<TransactionModel>> autoCompleteTransactions(Ref ref) => ref
    .watch(transactionRemoteDataSourceProvider)
    .watchAutoComplete(ref.watch(currentUserIdProvider));

/// Marca como pago, quando a data chega, o que o banco paga sozinho: contas
/// fixas em débito automático ou programadas, e transações pendentes com
/// "Marcar como paga na data".
///
/// Roda com o app aberto: ao abrir, na virada do dia e quando algo muda. O
/// que venceu com o app fechado é lançado na próxima abertura, com a data do
/// vencimento. Deve ser observado na raiz do app.
@Riverpod(keepAlive: true)
Future<void> autoPay(Ref ref) async {
  if (ref.watch(currentUserIdOrNullProvider) == null) return;

  // Tudo é lido antes do primeiro await, para registrar as dependências.
  final day = ref.watch(todayProvider);
  final startDay = ref.watch(monthStartDayProvider);
  final userId = ref.watch(currentUserIdProvider);
  final billSource = ref.watch(fixedBillDataSourceProvider);
  final txSource = ref.watch(transactionRemoteDataSourceProvider);
  final bills = ref.watch(watchFixedBillsProvider).value ?? const [];
  final pending = ref.watch(autoCompleteTransactionsProvider).value ?? const [];

  var failed = false;
  Future<bool> attempt(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (e, st) {
      AppLogger.error('autoPay', e, st);
      failed = true;
      return false;
    }
  }

  for (final t in pending) {
    if (t.date.isBefore(DateTime(day.year, day.month, day.day + 1))) {
      await attempt(() => txSource.completeIfDue(userId, t.id, day));
    }
  }
  for (final bill in bills) {
    if (bill.isIncome || !bill.payment.isAutomatic) continue;
    if (bill.autoFrom == null) {
      // Ao gravar, a lista de contas muda e este provider roda de novo.
      await attempt(() => billSource.startAutomatic(bill.id, day));
      continue;
    }
    for (final d in bill.automaticDues(day, startDay)) {
      final ok = await attempt(() => billSource.launchAutomatic(
            bill,
            month: d.month,
            due: d.due,
            startDay: startDay,
          ));
      // Lançar o vencimento seguinte faria a conta esquecer este.
      if (!ok) break;
    }
  }

  // Sem conexão, por exemplo: tenta de novo daqui a pouco.
  if (failed && ref.mounted) {
    final retry = Timer(const Duration(minutes: 5), ref.invalidateSelf);
    ref.onDispose(retry.cancel);
  }
}
