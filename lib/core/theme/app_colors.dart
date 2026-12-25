// lib/core/theme/app_colors.dart

import 'package:material_ui/material_ui.dart';

/// Cores fixas da paleta "Grafite e champagne".
///
/// Cores com significado (receita, despesa, avisos) mudam entre o tema claro e
/// o escuro: use `context.palette`, de [AppPalette].
abstract final class AppColors {
  static const Color graphite = Color(0xFF191919);
  static const Color graphiteSurface = Color(0xFF292929);

  /// Cor da marca: fundo de cartões de destaque, sempre com texto branco.
  static const Color brand = Color(0xFF40382D);
  static const String brandHex = '#40382D';
  static const Color champagne = Color(0xFFD5BB8D);

  /// Categoria sem cor ou já excluída.
  static const Color categoryOther = Color(0xFF78909C);

  /// Cor padrão usada antes desta paleta. Quem não escolheu outra ficou com
  /// ela gravada nas contas, metas e cartões.
  static const String _oldDefaultHex = '#1565C0';

  /// Cor gravada de uma conta, meta ou cartão, com o padrão antigo trocado
  /// pelo atual.
  static String storedHex(String? hex) =>
      hex == null || hex.toUpperCase() == _oldDefaultHex ? brandHex : hex;

  /// Preto ou branco, o que for legível sobre [background].
  static Color on(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
          ? Colors.white
          : graphite;
}

/// Cores com significado, uma versão para cada tema.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.income,
    required this.expense,
    required this.transfer,
    required this.success,
    required this.warning,
    required this.info,
    required this.danger,
    required this.card,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.isDark,
  });

  static const dark = AppPalette(
    income: Color(0xFF8FC5A3),
    expense: Color(0xFFDF9290),
    transfer: AppColors.champagne,
    success: Color(0xFF8FC5A3),
    warning: Color(0xFFE3AE72),
    info: AppColors.champagne,
    danger: Color(0xFFDF9290),
    card: AppColors.graphiteSurface,
    shimmerBase: Color(0xFF333333),
    shimmerHighlight: Color(0xFF444444),
    isDark: true,
  );

  static const light = AppPalette(
    income: Color(0xFF2F6B47),
    expense: Color(0xFFA8403D),
    transfer: Color(0xFF75592A),
    success: Color(0xFF2F6B47),
    warning: Color(0xFF97540F),
    info: Color(0xFF75592A),
    danger: Color(0xFFA8403D),
    card: Color(0xFFFFFBF5),
    shimmerBase: Color(0xFFE6E0D6),
    shimmerHighlight: Color(0xFFF6F2EA),
    isDark: false,
  );

  final Color income;
  final Color expense;
  final Color transfer;
  final Color success;
  final Color warning;
  final Color info;
  final Color danger;

  /// Fundo de cartões e folhas, destacado do fundo da tela.
  final Color card;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final bool isDark;

  /// Versão de uma cor escolhida pelo usuário que aparece sobre o fundo do
  /// tema, para ícones, textos e barras. No escuro, clareia as cores fechadas.
  Color readable(Color color) {
    if (!isDark) return color;
    if (color == AppColors.brand) return AppColors.champagne;
    final hsl = HSLColor.fromColor(color);
    if (hsl.lightness >= 0.68) return color;
    return hsl
        .withLightness(0.68)
        .withSaturation(hsl.saturation.clamp(0.0, 0.55))
        .toColor();
  }

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}
