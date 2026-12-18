// lib/core/utils/financial_period.dart

/// Período financeiro ("mês do salário").
///
/// Com [startDay] = 1 o período é o mês de calendário. Com outro dia, por
/// exemplo 25, o período de janeiro vai de 25/12 a 24/01: cada período leva
/// o nome do mês em que termina.
///
/// Em todo o app, um "mês" é representado por `DateTime(ano, mês)`.
abstract final class FinancialPeriod {
  /// Maior dia aceito: evita meses sem o dia (29 a 31).
  static const int maxStartDay = 28;

  static int _clamp(int startDay) => startDay.clamp(1, maxStartDay);

  /// Primeiro instante do período de [month].
  static DateTime start(DateTime month, int startDay) {
    final day = _clamp(startDay);
    return day == 1
        ? DateTime(month.year, month.month)
        : DateTime(month.year, month.month - 1, day);
  }

  /// Último instante (23:59:59) do período de [month].
  static DateTime end(DateTime month, int startDay) {
    final day = _clamp(startDay);
    return day == 1
        ? DateTime(month.year, month.month + 1, 0, 23, 59, 59)
        : DateTime(month.year, month.month, day - 1, 23, 59, 59);
  }

  /// Início e fim do período de [month].
  static (DateTime, DateTime) range(DateTime month, int startDay) =>
      (start(month, startDay), end(month, startDay));

  /// Mês (`DateTime(ano, mês)`) do período que contém [date].
  static DateTime monthOf(DateTime date, int startDay) {
    final day = _clamp(startDay);
    if (day == 1 || date.day < day) return DateTime(date.year, date.month);
    return DateTime(date.year, date.month + 1);
  }

  /// Mês do período atual.
  static DateTime current(int startDay, {DateTime? now}) =>
      monthOf(now ?? DateTime.now(), startDay);

  /// Texto curto do intervalo, ex.: "25/12 a 24/01".
  static String rangeLabel(DateTime month, int startDay) {
    String fmt(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
    return '${fmt(start(month, startDay))} a ${fmt(end(month, startDay))}';
  }
}
