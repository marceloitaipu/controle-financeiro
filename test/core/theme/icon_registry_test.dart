// test/core/theme/icon_registry_test.dart

import 'package:controle_financeiro/core/constants/default_categories.dart';
import 'package:controle_financeiro/core/theme/icon_registry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IconRegistry.fromCodePoint', () {
    test('devolve o mesmo ícone para todo ícone registrado', () {
      for (final icon in IconRegistry.all) {
        expect(IconRegistry.fromCodePoint(icon.codePoint), icon);
      }
    });

    test('cobre os ícones das categorias padrão', () {
      final categories = DefaultCategories.build(
        userId: 'u-1',
        idGenerator: () => 'id',
      );
      for (final category in categories) {
        expect(
          IconRegistry.all.map((i) => i.codePoint),
          contains(category.iconCodePoint),
          reason: category.name,
        );
      }
    });

    test('traduz codePoints antigos de contas para o ícone pretendido', () {
      expect(
        IconRegistry.fromCodePoint(0xe04c),
        Icons.account_balance_wallet_rounded,
      );
      expect(
        IconRegistry.fromCodePoint(0xf04c),
        Icons.currency_exchange_rounded,
      );
    });

    test('usa o ícone padrão para codePoint desconhecido', () {
      expect(IconRegistry.fromCodePoint(1), IconRegistry.fallback);
    });
  });
}
