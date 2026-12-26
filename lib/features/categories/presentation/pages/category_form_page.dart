// lib/features/categories/presentation/pages/category_form_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/subcategory.dart';
import '../providers/category_providers.dart';
import '../../../../core/theme/icon_registry.dart';
import '../../../../core/utils/app_logger.dart';

// ── Paleta de cores ────────────────────────────────────────────────────────────

const _kColorPalette = [
  '#E53935', // Vermelho
  '#D81B60', // Rosa
  '#8E24AA', // Roxo
  '#5E35B1', // Roxo escuro
  '#1E88E5', // Azul
  '#00ACC1', // Ciano
  '#00897B', // Verde azulado
  '#43A047', // Verde
  '#7CB342', // Verde claro
  '#F4511E', // Laranja escuro
  '#FB8C00', // Laranja
  '#F6BF26', // Amarelo
  '#6D4C41', // Marrom
  '#546E7A', // Cinza azulado
  '#455A64', // Cinza escuro
  '#1565C0', // Azul escuro
];

// ── Lista de ícones disponíveis ────────────────────────────────────────────────

typedef _IconOption = ({IconData icon, String label});

const List<_IconOption> _kIconOptions = [
  (icon: Icons.restaurant_rounded, label: 'Restaurante'),
  (icon: Icons.directions_car_rounded, label: 'Transporte'),
  (icon: Icons.home_rounded, label: 'Moradia'),
  (icon: Icons.favorite_rounded, label: 'Saúde'),
  (icon: Icons.school_rounded, label: 'Educação'),
  (icon: Icons.sports_esports_rounded, label: 'Lazer'),
  (icon: Icons.checkroom_rounded, label: 'Vestuário'),
  (icon: Icons.shopping_cart_rounded, label: 'Compras'),
  (icon: Icons.subscriptions_rounded, label: 'Assinaturas'),
  (icon: Icons.account_balance_wallet_rounded, label: 'Carteira'),
  (icon: Icons.work_rounded, label: 'Trabalho'),
  (icon: Icons.trending_up_rounded, label: 'Investimentos'),
  (icon: Icons.attach_money_rounded, label: 'Dinheiro'),
  (icon: Icons.account_balance_rounded, label: 'Banco'),
  (icon: Icons.payments_rounded, label: 'Pagamentos'),
  (icon: Icons.savings_rounded, label: 'Poupança'),
  (icon: Icons.local_hospital_rounded, label: 'Hospital'),
  (icon: Icons.flight_rounded, label: 'Viagem'),
  (icon: Icons.monetization_on_rounded, label: 'Receita'),
  (icon: Icons.card_giftcard_rounded, label: 'Presente'),
  (icon: Icons.fitness_center_rounded, label: 'Fitness'),
  (icon: Icons.local_gas_station_rounded, label: 'Combustível'),
  (icon: Icons.movie_rounded, label: 'Cinema'),
  (icon: Icons.smartphone_rounded, label: 'Tecnologia'),
  (icon: Icons.pets_rounded, label: 'Pets'),
  (icon: Icons.sports_soccer_rounded, label: 'Esportes'),
  (icon: Icons.coffee_rounded, label: 'Café'),
  (icon: Icons.construction_rounded, label: 'Reformas'),
  (icon: Icons.electrical_services_rounded, label: 'Contas'),
  (icon: Icons.child_care_rounded, label: 'Crianças'),
  (icon: Icons.family_restroom_rounded, label: 'Família'),
  (icon: Icons.delivery_dining_rounded, label: 'Delivery'),
  (icon: Icons.laptop_rounded, label: 'Computador'),
  (icon: Icons.wifi_rounded, label: 'Internet'),
  (icon: Icons.menu_book_rounded, label: 'Livros'),
  (icon: Icons.celebration_rounded, label: 'Festa'),
  (icon: Icons.water_drop_rounded, label: 'Água'),
  (icon: Icons.apartment_rounded, label: 'Prédio'),
  (icon: Icons.chair_rounded, label: 'Móveis'),
  (icon: Icons.kitchen_rounded, label: 'Cozinha'),
  (icon: Icons.receipt_long_rounded, label: 'Imposto'),
  (icon: Icons.volunteer_activism_rounded, label: 'Doação'),
  (icon: Icons.medication_rounded, label: 'Remédio'),
  (icon: Icons.blender_rounded, label: 'Suplemento'),
  (icon: Icons.spa_rounded, label: 'Estética'),
  (icon: Icons.eco_rounded, label: 'Hortifruti'),
  (icon: Icons.kebab_dining_rounded, label: 'Carnes'),
  (icon: Icons.cleaning_services_rounded, label: 'Limpeza'),
  (icon: Icons.local_taxi_rounded, label: 'Táxi'),
  (icon: Icons.car_repair_rounded, label: 'Oficina'),
  (icon: Icons.shield_rounded, label: 'Seguro'),
  (icon: Icons.local_parking_rounded, label: 'Estacionamento'),
  (icon: Icons.ice_skating_rounded, label: 'Calçado'),
  (icon: Icons.watch_rounded, label: 'Acessório'),
  (icon: Icons.category_rounded, label: 'Outros'),
];

/// Tamanho máximo do nome aceito pelas regras do Firestore.
const _kMaxNameLength = 64;

/// Formulário para criar ou editar uma categoria ou subcategoria.
///
/// - Criar: [category] == null, [initialType] define o tipo pré-selecionado
/// - Editar: [category] é a categoria existente
/// - Subcategoria: [parent] é a categoria principal, e [subcategory] é a
///   subcategoria a editar, ou null para criar
class CategoryFormPage extends ConsumerStatefulWidget {
  const CategoryFormPage({
    super.key,
    this.category,
    this.initialType,
    this.parent,
    this.subcategory,
  });

  final Category? category;
  final CategoryType? initialType;
  final Category? parent;
  final Subcategory? subcategory;

  @override
  ConsumerState<CategoryFormPage> createState() =>
      _CategoryFormPageState();
}

class _CategoryFormPageState extends ConsumerState<CategoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  late CategoryType _selectedType;
  /// Nula só em subcategorias: usa a cor da categoria principal.
  String? _selectedColorHex;
  late IconData _selectedIcon;

  bool _savingSubcategory = false;

  bool get _isSubcategory => widget.parent != null;
  bool get _isEditMode =>
      widget.category != null || widget.subcategory != null;
  String get _noun => _isSubcategory ? 'subcategoria' : 'categoria';

  Color get _selectedColor =>
      parseHexColor(_selectedColorHex ?? widget.parent!.colorHex);

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    final sub = widget.subcategory;
    _nameController = TextEditingController(text: c?.name ?? sub?.name ?? '');
    _selectedType = c?.type ??
        widget.parent?.type ??
        widget.initialType ??
        CategoryType.expense;
    _selectedColorHex =
        _isSubcategory ? sub?.colorHex : c?.colorHex ?? _kColorPalette.first;
    final codePoint =
        c?.iconCodePoint ?? sub?.iconCodePoint ?? widget.parent?.iconCodePoint;
    _selectedIcon = codePoint != null
        ? IconRegistry.fromCodePoint(codePoint)
        : _kIconOptions.first.icon;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Mensagem de erro do nome, ou null se ele serve.
  String? _validateName(String? value) {
    final name = (value ?? '').normalized;
    if (name.isEmpty) return 'Informe um nome';
    if (value!.trim().length > _kMaxNameLength) {
      return 'Use até $_kMaxNameLength letras';
    }
    final lookup = ref.read(categoryLookupProvider);
    final repeated = _isSubcategory
        ? lookup.of(widget.parent!.id).any((s) =>
            s.id != widget.subcategory?.id && s.name.normalized == name)
        : lookup.categories.any((c) =>
            c.id != widget.category?.id &&
            c.type == _selectedType &&
            c.name.normalized == name);
    return repeated
        ? 'Já existe uma $_noun com esse nome (veja também as arquivadas)'
        : null;
  }

  Future<void> _saveSubcategory() async {
    final old = widget.subcategory;
    final siblings = ref.read(categoryLookupProvider).of(widget.parent!.id);
    setState(() => _savingSubcategory = true);
    try {
      await ref.read(subcategoryDataSourceProvider).save(Subcategory(
            id: old?.id ?? '',
            userId: ref.read(currentUserIdProvider),
            categoryId: widget.parent!.id,
            name: _nameController.text.trim(),
            iconCodePoint: _selectedIcon.codePoint,
            iconFontFamily: _selectedIcon.fontFamily ?? 'MaterialIcons',
            colorHex: _selectedColorHex,
            isArchived: old?.isArchived ?? false,
            // Nova: vai para o fim da lista.
            sortOrder: old == null
                ? siblings.fold<int>(
                    0,
                    (next, s) =>
                        (s.sortOrder ?? -1) >= next ? s.sortOrder! + 1 : next,
                  )
                : old.sortOrder,
            createdAt: old?.createdAt ?? DateTime.now(),
          ));
      if (mounted) context.pop();
    } catch (e, st) {
      AppLogger.error('Salvar subcategoria', e, st);
      if (!mounted) return;
      setState(() => _savingSubcategory = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao salvar subcategoria.')),
      );
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isSubcategory) return _saveSubcategory();

    final old = widget.category;
    final now = DateTime.now();

    final category = Category(
      id: old?.id ?? '',
      userId: ref.read(currentUserIdProvider),
      name: _nameController.text.trim(),
      type: _selectedType,
      colorHex: _selectedColorHex!,
      iconCodePoint: _selectedIcon.codePoint,
      iconFontFamily: _selectedIcon.fontFamily ?? 'MaterialIcons',
      isDefault: old?.isDefault ?? false,
      isArchived: old?.isArchived ?? false,
      sortOrder: old?.sortOrder,
      createdAt: old?.createdAt ?? now,
      updatedAt: old == null ? null : now,
    );

    final notifier = ref.read(categoryProvider.notifier);
    final success = _isEditMode
        ? await notifier.updateCategory(category)
        : await notifier.createCategory(category);

    if (success && mounted) {
      context.pop();
    } else if (mounted) {
      final error = ref.read(categoryProvider).asError?.error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              error is Failure ? error.message : 'Erro ao salvar categoria.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        ref.watch(categoryProvider).isLoading || _savingSubcategory;
    // Mantém as listas carregadas para conferir nomes repetidos.
    ref.watch(categoryLookupProvider);

    return Scaffold(
      appBar: AppBar(
        title:
            Text(_isEditMode ? 'Editar $_noun' : 'Nova $_noun'),
        actions: [
          if (isLoading)
            const Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _save,
              child: const Text('Salvar'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl2),
          children: [
            // ── Preview ─────────────────────────────────────────────────
            _CategoryPreview(
              name: _nameController.text.isEmpty
                  ? 'Prévia'
                  : _nameController.text,
              icon: _selectedIcon,
              color: context.palette.readable(_selectedColor),
              type: _selectedType,
              parentName: widget.parent?.name,
            ),
            const SizedBox(height: AppSpacing.xl2),

            // ── Tipo (somente criação) ───────────────────────────────────
            if (!_isEditMode && !_isSubcategory) ...[
              const _SectionLabel('Tipo'),
              const SizedBox(height: AppSpacing.sm),
              _TypeToggle(
                selected: _selectedType,
                onChanged: (t) => setState(() => _selectedType = t),
              ),
              const SizedBox(height: AppSpacing.xl2),
            ],

            // ── Nome ─────────────────────────────────────────────────────
            const _SectionLabel('Nome'),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: 'Nome da $_noun',
              hint: _isSubcategory
                  ? null
                  : _selectedType == CategoryType.expense
                  ? 'Ex: Mercado, Farmácia, Aluguel'
                  : 'Ex: Salário, Freelance, Dividendos',
              controller: _nameController,
              validator: _validateName,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.xl2),

            // ── Cor ──────────────────────────────────────────────────────
            const _SectionLabel('Cor'),
            const SizedBox(height: AppSpacing.sm),
            _ColorPicker(
              selectedHex: _selectedColorHex,
              parentColor: widget.parent?.color,
              onChanged: (hex) =>
                  setState(() => _selectedColorHex = hex),
            ),
            const SizedBox(height: AppSpacing.xl2),

            // ── Ícone ────────────────────────────────────────────────────
            const _SectionLabel('Ícone'),
            const SizedBox(height: AppSpacing.sm),
            _IconGrid(
              selectedIcon: _selectedIcon,
              accentColor: context.palette.readable(_selectedColor),
              onChanged: (icon) =>
                  setState(() => _selectedIcon = icon),
            ),
            const SizedBox(height: AppSpacing.xl3),

            // ── Botão salvar ─────────────────────────────────────────────
            FilledButton(
              onPressed: isLoading ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: _selectedColor,
                foregroundColor: AppColors.on(_selectedColor),
              ),
              child: Text(
                _isEditMode ? 'Salvar alterações' : 'Criar $_noun',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Preview card ───────────────────────────────────────────────────────────────

class _CategoryPreview extends StatelessWidget {
  const _CategoryPreview({
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.parentName,
  });

  /// Categoria principal, na prévia de uma subcategoria.
  final String? parentName;
  final String name;
  final IconData icon;
  final Color color;
  final CategoryType type;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isIncome = type == CategoryType.income;
    final typeColor = isIncome ? context.palette.income : context.palette.expense;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: AppRadius.cardRadius,
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: AppRadius.fullRadius,
                    border: Border.all(
                      color: typeColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    parentName ?? (isIncome ? 'Receita' : 'Despesa'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: typeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Seletor de tipo ────────────────────────────────────────────────────────────

class _TypeToggle extends StatelessWidget {
  const _TypeToggle({
    required this.selected,
    required this.onChanged,
  });

  final CategoryType selected;
  final ValueChanged<CategoryType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TypeButton(
            label: 'Despesa',
            icon: Icons.arrow_downward_rounded,
            color: context.palette.expense,
            isSelected: selected == CategoryType.expense,
            onTap: () => onChanged(CategoryType.expense),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _TypeButton(
            label: 'Receita',
            icon: Icons.arrow_upward_rounded,
            color: context.palette.income,
            isSelected: selected == CategoryType.income,
            onTap: () => onChanged(CategoryType.income),
          ),
        ),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(
            color: isSelected
                ? color
                : Theme.of(context).colorScheme.outline,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? color
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected
                    ? color
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Seletor de cor ─────────────────────────────────────────────────────────────

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({
    required this.selectedHex,
    required this.onChanged,
    this.parentColor,
  });

  final String? selectedHex;
  final ValueChanged<String?> onChanged;

  /// Cor da categoria principal: a primeira opção de uma subcategoria.
  final Color? parentColor;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [if (parentColor != null) null, ..._kColorPalette].map((hex) {
        final isSelected = hex == selectedHex;
        final color = hex == null ? parentColor! : parseHexColor(hex);
        return Tooltip(
          message: hex == null ? 'Cor da categoria' : '',
          child: GestureDetector(
          onTap: () => onChanged(hex),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(
                      color: Theme.of(context).colorScheme.onSurface,
                      width: 3,
                    )
                  : null,
            ),
            child: isSelected
                ? Icon(Icons.check, color: AppColors.on(color), size: 18)
                : hex == null
                    ? Icon(Icons.link_rounded,
                        color: AppColors.on(color), size: 18)
                    : null,
          ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Grid de ícones ─────────────────────────────────────────────────────────────

class _IconGrid extends StatelessWidget {
  const _IconGrid({
    required this.selectedIcon,
    required this.accentColor,
    required this.onChanged,
  });

  final IconData selectedIcon;
  final Color accentColor;
  final ValueChanged<IconData> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1,
      ),
      itemCount: _kIconOptions.length,
      itemBuilder: (_, index) {
        final opt = _kIconOptions[index];
        final isSelected = opt.icon.codePoint == selectedIcon.codePoint;
        return Tooltip(
          message: opt.label,
          child: GestureDetector(
            onTap: () => onChanged(opt.icon),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              decoration: BoxDecoration(
                color: isSelected
                    ? accentColor.withValues(alpha: 0.15)
                    : colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                borderRadius: AppRadius.cardRadius,
                border: Border.all(
                  color: isSelected
                      ? accentColor
                      : colorScheme.outlineVariant
                          .withValues(alpha: 0.4),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Icon(
                opt.icon,
                color: isSelected
                    ? accentColor
                    : colorScheme.onSurfaceVariant,
                size: 22,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
