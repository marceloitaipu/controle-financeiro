// lib/core/theme/app_text_styles.dart

import 'package:material_ui/material_ui.dart';

/// Estilos de texto reutilizáveis que complementam o TextTheme do Material 3.
/// Use esses estilos para casos específicos não cobertos pelo tema.
abstract final class AppTextStyles {
  // ── Família base ─────────────────────────────────────────────────────────
  static TextStyle get _base => const TextStyle(fontFamily: 'Inter');

  // ── Valores monetários ────────────────────────────────────────────────────
  static TextStyle get currencyLarge => TextStyle(
        fontFamily: 'Inter',
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
      );

  static TextStyle get currencyMedium => TextStyle(
        fontFamily: 'Inter',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      );

  static TextStyle get currencySmall => TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      );

  // ── Labels de categoria / chip ────────────────────────────────────────────
  static TextStyle get categoryLabel => _base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      );

  // ── Rótulos de seção ──────────────────────────────────────────────────────
  static TextStyle get sectionTitle => _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      );

  // ── Percentuais de progresso ──────────────────────────────────────────────
  static TextStyle get percentLabel => TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        fontWeight: FontWeight.w700,
      );

  // ── Data compacta ─────────────────────────────────────────────────────────
  static TextStyle get dateCompact => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      );
}
