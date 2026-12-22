// lib/features/home/presentation/providers/dashboard_provider.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/month_start_day_provider.dart';

part 'dashboard_provider.g.dart';

// ── Mês selecionado ───────────────────────────────────────────────────────────

/// Controla o período (mês do salário) exibido no dashboard.
/// Inicializa com o período atual e permite avançar até um ano,
/// para ver as contas que vão vencer.
@riverpod
class SelectedMonthNotifier extends _$SelectedMonthNotifier {
  DateTime get _current =>
      FinancialPeriod.current(ref.read(monthStartDayProvider));

  @override
  DateTime build() => FinancialPeriod.current(ref.watch(monthStartDayProvider));

  /// Navega para o período anterior.
  void selectPrevious() {
    state = DateTime(state.year, state.month - 1);
  }

  /// Navega para o próximo período, até um ano à frente.
  void selectNext() {
    if (canSelectNext) state = DateTime(state.year, state.month + 1);
  }

  /// Se ainda dá para avançar.
  bool get canSelectNext =>
      state.isBefore(DateTime(_current.year, _current.month + 12));

  /// Volta para o período atual.
  void resetToCurrentMonth() {
    state = _current;
  }

  /// Verdadeiro se o período selecionado é o atual.
  bool get isCurrentMonth => state == _current;
}

// ── Visibilidade do saldo ─────────────────────────────────────────────────────

/// Controla se o saldo total é exibido ou ocultado (•••••).
@riverpod
class BalanceVisibilityNotifier extends _$BalanceVisibilityNotifier {
  @override
  bool build() => true;

  void toggle() => state = !state;
}
