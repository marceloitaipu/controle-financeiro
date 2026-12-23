// lib/shared/providers/month_start_day_provider.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/financial_period.dart';
import 'shared_preferences_provider.dart';

part 'month_start_day_provider.g.dart';

/// Dia em que começa o período financeiro (1 = mês de calendário).
///
/// Padrão: dia 25 ([AppConstants.kDefaultMonthStartDay]). Persistido em
/// [SharedPreferences]. Ex.: 25 faz o período de dezembro ir de
/// 25/12 a 24/01. Ver [FinancialPeriod].
@Riverpod(keepAlive: true)
class MonthStartDay extends _$MonthStartDay {
  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getInt(AppConstants.kMonthStartDayKey) ??
        AppConstants.kDefaultMonthStartDay;
    return saved.clamp(1, FinancialPeriod.maxStartDay);
  }

  Future<void> setDay(int day) async {
    final value = day.clamp(1, FinancialPeriod.maxStartDay);
    await ref
        .read(sharedPreferencesProvider)
        .setInt(AppConstants.kMonthStartDayKey, value);
    state = value;
  }
}
