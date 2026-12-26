// lib/core/theme/icon_registry.dart

import 'package:material_ui/material_ui.dart';

/// Converte o `iconCodePoint` salvo no Firestore em um [IconData] constante.
///
/// O Flutter só consegue remover da fonte os ícones não usados (tree shaking,
/// ativo no build de release) quando todo [IconData] é uma constante.
/// Criar `IconData(codePoint)` em tempo de execução faz o build de release
/// falhar. Por isso, todo ícone que o usuário pode escolher precisa estar
/// listado em [all], e a tela usa [fromCodePoint] para exibi-lo.
abstract final class IconRegistry {
  /// Ícone exibido quando o codePoint salvo não é reconhecido.
  static const IconData fallback = Icons.category_rounded;

  /// Ícones disponíveis para contas.
  static const List<IconData> accountIcons = [
    Icons.account_balance_wallet_rounded,
    Icons.account_balance_rounded,
    Icons.savings_rounded,
    Icons.credit_card_rounded,
    Icons.trending_up_rounded,
    Icons.attach_money_rounded,
    Icons.local_atm_rounded,
    Icons.payments_rounded,
    Icons.store_rounded,
    Icons.home_rounded,
    Icons.monetization_on_rounded,
    Icons.currency_exchange_rounded,
  ];

  /// Ícones disponíveis para categorias (inclui os das categorias padrão).
  static const List<IconData> categoryIcons = [
    Icons.restaurant_rounded,
    Icons.directions_car_rounded,
    Icons.home_rounded,
    Icons.favorite_rounded,
    Icons.school_rounded,
    Icons.sports_esports_rounded,
    Icons.checkroom_rounded,
    Icons.shopping_cart_rounded,
    Icons.subscriptions_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.work_rounded,
    Icons.trending_up_rounded,
    Icons.attach_money_rounded,
    Icons.account_balance_rounded,
    Icons.payments_rounded,
    Icons.savings_rounded,
    Icons.local_hospital_rounded,
    Icons.flight_rounded,
    Icons.monetization_on_rounded,
    Icons.card_giftcard_rounded,
    Icons.fitness_center_rounded,
    Icons.local_gas_station_rounded,
    Icons.movie_rounded,
    Icons.smartphone_rounded,
    Icons.pets_rounded,
    Icons.sports_soccer_rounded,
    Icons.coffee_rounded,
    Icons.construction_rounded,
    Icons.electrical_services_rounded,
    Icons.child_care_rounded,
    Icons.family_restroom_rounded,
    Icons.add_circle_outline_rounded,
    Icons.remove_circle_outline_rounded,
    ...subcategoryIcons,
  ];

  /// Ícones que chegaram com as subcategorias.
  static const List<IconData> subcategoryIcons = [
    Icons.category_rounded,
    Icons.delivery_dining_rounded,
    Icons.laptop_rounded,
    Icons.wifi_rounded,
    Icons.menu_book_rounded,
    Icons.celebration_rounded,
    Icons.water_drop_rounded,
    Icons.apartment_rounded,
    Icons.chair_rounded,
    Icons.kitchen_rounded,
    Icons.receipt_long_rounded,
    Icons.volunteer_activism_rounded,
    Icons.medication_rounded,
    Icons.blender_rounded,
    Icons.spa_rounded,
    Icons.eco_rounded,
    Icons.kebab_dining_rounded,
    Icons.cleaning_services_rounded,
    Icons.local_taxi_rounded,
    Icons.car_repair_rounded,
    Icons.shield_rounded,
    Icons.local_parking_rounded,
    Icons.ice_skating_rounded,
    Icons.watch_rounded,
  ];

  /// Ícones disponíveis para metas.
  static const List<IconData> goalIcons = [
    Icons.home_rounded,
    Icons.directions_car_rounded,
    Icons.flight_rounded,
    Icons.school_rounded,
    Icons.favorite_rounded,
    Icons.laptop_rounded,
    Icons.savings_rounded,
    Icons.celebration_rounded,
    Icons.star_rounded,
    Icons.beach_access_rounded,
    Icons.fitness_center_rounded,
    Icons.restaurant_rounded,
  ];

  /// Todos os ícones que podem ser salvos pelo app.
  static const List<IconData> all = [
    fallback,
    ...accountIcons,
    ...categoryIcons,
    ...goalIcons,
  ];

  /// codePoints gravados por versões antigas da tela de contas. Eles não
  /// correspondiam aos ícones pretendidos (ex.: 0xe04c é `add_business`, não
  /// a carteira), então são traduzidos para o ícone que o usuário escolheu.
  static const Map<int, IconData> _legacyAccountCodePoints = {
    0xe04c: Icons.account_balance_wallet_rounded,
    0xe0b2: Icons.account_balance_rounded,
    0xf8f0: Icons.savings_rounded,
    0xe1ba: Icons.credit_card_rounded,
    0xe6e1: Icons.trending_up_rounded,
    0xe227: Icons.attach_money_rounded,
    0xeac5: Icons.local_atm_rounded,
    0xf1a7: Icons.payments_rounded,
    0xe3a6: Icons.store_rounded,
    0xe88a: Icons.home_rounded,
    0xe915: Icons.monetization_on_rounded,
    0xf04c: Icons.currency_exchange_rounded,
  };

  static final Map<int, IconData> _byCodePoint = {
    for (final icon in all) icon.codePoint: icon,
  };

  /// Retorna o ícone constante para [codePoint], ou [fallback].
  static IconData fromCodePoint(int codePoint) =>
      _byCodePoint[codePoint] ??
      _legacyAccountCodePoints[codePoint] ??
      fallback;
}
