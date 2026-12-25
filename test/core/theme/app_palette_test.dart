// test/core/theme/app_palette_test.dart

import 'dart:math';

import 'package:controle_financeiro/core/constants/default_categories.dart';
import 'package:controle_financeiro/core/theme/app_colors.dart';
import 'package:controle_financeiro/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('escuro', AppTheme.dark),
    ('claro', AppTheme.light),
  ]) {
    final palette = theme.extension<AppPalette>()!;
    final scheme = theme.colorScheme;

    test('tema $name: cores legíveis sobre a tela e os cartões', () {
      final foregrounds = {
        'income': palette.income,
        'expense': palette.expense,
        'transfer': palette.transfer,
        'success': palette.success,
        'warning': palette.warning,
        'info': palette.info,
        'danger': palette.danger,
        'primary': scheme.primary,
        'onSurface': scheme.onSurface,
        'onSurfaceVariant': scheme.onSurfaceVariant,
      };
      for (final MapEntry(:key, :value) in foregrounds.entries) {
        for (final background in [
          theme.scaffoldBackgroundColor,
          palette.card,
        ]) {
          expect(_contrast(value, background), greaterThanOrEqualTo(4.5),
              reason: '$key sobre $background');
        }
      }
      expect(_contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5));
    });
  }

  test('no escuro, as cores das categorias são clareadas até ficar legíveis',
      () {
    const palette = AppPalette.dark;
    for (final category in DefaultCategories.build(
      userId: 'u',
      idGenerator: () => 'id',
    )) {
      expect(
        _contrast(palette.readable(category.color), palette.card),
        greaterThanOrEqualTo(4.5),
        reason: category.name,
      );
    }
    expect(palette.readable(AppColors.brand), AppColors.champagne);
  });

  test('o padrão antigo gravado passa a usar a cor da marca', () {
    expect(AppColors.storedHex(null), AppColors.brandHex);
    expect(AppColors.storedHex('#1565c0'), AppColors.brandHex);
    expect(AppColors.storedHex('#2E7D32'), '#2E7D32');
  });
}
