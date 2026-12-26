// lib/core/constants/default_subcategories.dart

import 'package:material_ui/material_ui.dart';

/// Subcategoria sugerida. [key] entra no id do documento e não pode mudar:
/// é o que impede a criação repetida.
typedef SubcategorySeed = ({String key, String name, IconData icon});

/// Subcategorias sugeridas, pelo nome da categoria de despesa.
const Map<String, List<SubcategorySeed>> kDefaultSubcategories = {
  'Alimentação': [
    (
      key: 'lanches-delivery',
      name: 'Lanches e delivery (iFood)',
      icon: Icons.delivery_dining_rounded,
    ),
    (key: 'restaurantes', name: 'Restaurantes', icon: Icons.restaurant_rounded),
    (
      key: 'padarias-cafeterias',
      name: 'Padarias e cafeterias',
      icon: Icons.coffee_rounded,
    ),
  ],
  'Assinaturas': [
    (key: 'streaming', name: 'Streaming', icon: Icons.movie_rounded),
    (
      key: 'softwares-ia',
      name: 'Softwares e inteligência artificial',
      icon: Icons.laptop_rounded,
    ),
    (
      key: 'telefonia-internet',
      name: 'Telefonia e internet',
      icon: Icons.wifi_rounded,
    ),
    (
      key: 'outras-assinaturas',
      name: 'Outras assinaturas',
      icon: Icons.subscriptions_rounded,
    ),
  ],
  'Educação': [
    (
      key: 'mensalidades',
      name: 'Mensalidades escolares',
      icon: Icons.school_rounded,
    ),
    (
      key: 'cursos-treinamentos',
      name: 'Cursos e treinamentos',
      icon: Icons.work_rounded,
    ),
    (
      key: 'material-livros',
      name: 'Material escolar e livros',
      icon: Icons.menu_book_rounded,
    ),
  ],
  'Lazer': [
    (key: 'viagens', name: 'Viagens', icon: Icons.flight_rounded),
    (
      key: 'passeios-entretenimento',
      name: 'Passeios e entretenimento',
      icon: Icons.celebration_rounded,
    ),
    (
      key: 'jogos-hobbies',
      name: 'Jogos e hobbies',
      icon: Icons.sports_esports_rounded,
    ),
  ],
  'Moradia': [
    (key: 'aluguel', name: 'Aluguel', icon: Icons.home_rounded),
    (
      key: 'energia-eletrica',
      name: 'Energia elétrica',
      icon: Icons.electrical_services_rounded,
    ),
    (key: 'agua', name: 'Água', icon: Icons.water_drop_rounded),
    (
      key: 'condominio-iptu',
      name: 'Condomínio e IPTU',
      icon: Icons.apartment_rounded,
    ),
    // Encanador, eletricista, jardinagem, ferramentas e pequenos reparos.
    (
      key: 'manutencao-residencial',
      name: 'Manutenção residencial',
      icon: Icons.construction_rounded,
    ),
    (
      key: 'moveis-eletrodomesticos',
      name: 'Móveis e eletrodomésticos',
      icon: Icons.chair_rounded,
    ),
    (
      key: 'utensilios-decoracao',
      name: 'Utensílios e decoração',
      icon: Icons.kitchen_rounded,
    ),
  ],
  'Outros (saída)': [
    (
      key: 'impostos-tributos',
      name: 'Impostos e tributos',
      icon: Icons.receipt_long_rounded,
    ),
    (
      key: 'emprestimos-financiamentos',
      name: 'Empréstimos e financiamentos',
      icon: Icons.payments_rounded,
    ),
    (
      key: 'tarifas-bancarias',
      name: 'Tarifas bancárias',
      icon: Icons.account_balance_rounded,
    ),
    (key: 'presentes', name: 'Presentes', icon: Icons.card_giftcard_rounded),
    (
      key: 'doacoes',
      name: 'Doações',
      icon: Icons.volunteer_activism_rounded,
    ),
    (
      key: 'despesas-diversas',
      name: 'Despesas diversas',
      icon: Icons.category_rounded,
    ),
  ],
  'Saúde': [
    (key: 'medicamentos', name: 'Medicamentos', icon: Icons.medication_rounded),
    (
      key: 'consultas-exames',
      name: 'Consultas e exames',
      icon: Icons.local_hospital_rounded,
    ),
    (key: 'plano-saude', name: 'Plano de saúde', icon: Icons.favorite_rounded),
    (key: 'academia', name: 'Academia', icon: Icons.fitness_center_rounded),
    (key: 'suplementos', name: 'Suplementos', icon: Icons.blender_rounded),
    (
      key: 'estetica-cuidados',
      name: 'Estética e cuidados pessoais',
      icon: Icons.spa_rounded,
    ),
  ],
  'Supermercado': [
    (
      key: 'compras-gerais',
      name: 'Compras gerais',
      icon: Icons.shopping_cart_rounded,
    ),
    (key: 'hortifruti', name: 'Hortifruti', icon: Icons.eco_rounded),
    (key: 'acougue', name: 'Açougue', icon: Icons.kebab_dining_rounded),
    (
      key: 'limpeza-higiene',
      name: 'Limpeza e higiene',
      icon: Icons.cleaning_services_rounded,
    ),
  ],
  'Transporte': [
    (key: 'uber-99', name: 'Uber e 99', icon: Icons.local_taxi_rounded),
    (
      key: 'combustivel',
      name: 'Combustível',
      icon: Icons.local_gas_station_rounded,
    ),
    (
      key: 'manutencao-veiculo',
      name: 'Manutenção do veículo',
      icon: Icons.car_repair_rounded,
    ),
    (
      key: 'seguro-veicular',
      name: 'Seguro veicular',
      icon: Icons.shield_rounded,
    ),
    (
      key: 'ipva-licenciamento',
      name: 'IPVA e licenciamento',
      icon: Icons.receipt_long_rounded,
    ),
    (
      key: 'estacionamento-pedagio',
      name: 'Estacionamento e pedágio',
      icon: Icons.local_parking_rounded,
    ),
  ],
  'Vestuário': [
    (key: 'roupas', name: 'Roupas', icon: Icons.checkroom_rounded),
    (key: 'calcados', name: 'Calçados', icon: Icons.ice_skating_rounded),
    (key: 'acessorios', name: 'Acessórios', icon: Icons.watch_rounded),
  ],
};
