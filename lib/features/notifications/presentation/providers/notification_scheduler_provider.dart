// lib/features/notifications/presentation/providers/notification_scheduler_provider.dart

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../fixed_bills/domain/fixed_bill_summary.dart';
import '../../../fixed_bills/presentation/providers/fixed_bill_providers.dart';
import '../../data/services/local_notification_service.dart';
import 'notification_preferences_provider.dart';

part 'notification_scheduler_provider.g.dart';

/// Agendador reativo de notificações locais.
///
/// Observa as preferências e as contas fixas e reagenda ou cancela o
/// lembrete diário, o relatório semanal e os avisos de vencimento sempre
/// que algo muda (por exemplo, ao pagar uma conta o aviso dela some).
///
/// Deve ser assistido (watched) em um widget de vida longa — ex: [HomePage] —
/// para garantir que o agendamento ocorra ao abrir o app.
@Riverpod(keepAlive: true)
Future<void> notificationScheduler(Ref ref) async {
  // flutter_local_notifications não suporta web
  if (kIsWeb) return;

  final prefs = ref.watch(notificationPreferencesProvider);
  final service = LocalNotificationService.instance;

  // Lê as contas antes de qualquer await, para o Riverpod registrar as
  // dependências.
  // Sem usuário logado, os avisos (com nomes e valores das contas) saem.
  final userId = ref.watch(currentUserIdOrNullProvider);
  final wantBills = prefs.billReminders && userId != null;
  List<BillStatus>? current;
  List<BillStatus>? next;
  if (wantBills) {
    final startDay = ref.watch(monthStartDayProvider);
    final month = FinancialPeriod.current(startDay);
    current = ref.watch(billStatusListProvider(month)).value;
    next = ref
        .watch(billStatusListProvider(DateTime(month.year, month.month + 1)))
        .value;
  }

  if (prefs.dailyReminder) {
    await service.scheduleDailyReminder(
        prefs.dailyReminderHour, prefs.dailyReminderMinute);
  } else {
    await service.cancelDailyReminder();
  }

  if (prefs.weeklyReport) {
    await service.scheduleWeeklyReport();
  } else {
    await service.cancelWeeklyReport();
  }

  if (!wantBills) {
    await service.cancelBillReminders();
  } else if (current != null && next != null) {
    await service.scheduleBillReminders(billReminders([...current, ...next]));
  }
}
