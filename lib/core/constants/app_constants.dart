// lib/core/constants/app_constants.dart

/// Constantes globais do aplicativo.
/// Nunca use strings literais espalhadas pelo código — centralize aqui.
abstract final class AppConstants {
  // ── Identidade do App ───────────────────────────────────────────────────
  static const String appName = 'Controle Financeiro';
  /// Muda sozinha a cada publicação: o site e o APK gerados do mesmo commit
  /// têm o mesmo número (ver tool/version_args.sh).
  static const String appVersion =
      String.fromEnvironment('APP_VERSION', defaultValue: 'desenvolvimento');

  /// Data e hora da publicação, no horário de Brasília.
  static const String appVersionDate = String.fromEnvironment('APP_DATE');

  // ── Locale ──────────────────────────────────────────────────────────────
  static const String defaultLocale = 'pt_BR';
  static const String defaultCurrency = 'BRL';
  static const String defaultCurrencySymbol = 'R\$';

  // ── Paginação ───────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;

  // ── Armazenamento local (chaves SharedPreferences) ──────────────────────
  static const String kThemeModeKey = 'theme_mode';
  static const String kMonthStartDayKey = 'month_start_day';

  /// Início padrão do mês financeiro: dia 25, quando cai o salário.
  static const int kDefaultMonthStartDay = 25;
  static const String kOnboardingDoneKey = 'onboarding_done';
  static const String kSelectedAccountIdKey = 'selected_account_id';

  // ── Preferências de notificação ───────────────────────────────────────────
  static const String kNotifDailyReminder = 'notif_daily_reminder';
  static const String kNotifDailyHour = 'notif_daily_hour';
  static const String kNotifDailyMinute = 'notif_daily_minute';
  static const String kNotifBudgetAlerts = 'notif_budget_alerts';
  static const String kNotifGoalReminders = 'notif_goal_reminders';
  static const String kNotifWeeklyReport = 'notif_weekly_report';
  static const String kNotifBillReminders = 'notif_bill_reminders';

  // ── Preferência de moeda ────────────────────────────────────────────────
  static const String kCurrencyKey = 'currency';

  // ── Firebase Storage paths ───────────────────────────────────────────────
  static const String storageAvatarsPath = 'avatars';

  // ── Limites de negócio ──────────────────────────────────────────────────
  static const int maxAttachmentsPerTransaction = 5;
  static const double maxTransactionAmountBRL = 9999999.99;
  static const int maxCategoryNameLength = 40;
  static const int maxGoalNameLength = 60;
  static const int maxNotesLength = 500;

  // ── Durations ────────────────────────────────────────────────────────────
  static const Duration snackBarDuration = Duration(seconds: 3);
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 600);
}
