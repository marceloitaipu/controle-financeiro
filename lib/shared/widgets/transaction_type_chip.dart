// lib/shared/widgets/transaction_type_chip.dart

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Tipo de transação.
enum TransactionType { income, expense, transfer }

extension TransactionTypeLabel on TransactionType {
  String get label => switch (this) {
        TransactionType.income => 'Receita',
        TransactionType.expense => 'Despesa',
        TransactionType.transfer => 'Transferência',
      };

  IconData get icon => switch (this) {
        TransactionType.income => Icons.arrow_downward_rounded,
        TransactionType.expense => Icons.arrow_upward_rounded,
        TransactionType.transfer => Icons.swap_horiz_rounded,
      };

  Color color(BuildContext context) => switch (this) {
        TransactionType.income => context.palette.income,
        TransactionType.expense => context.palette.expense,
        TransactionType.transfer => context.palette.transfer,
      };
}

/// Seletor de tipo de transação em chips horizontais.
///
/// Uso:
/// ```dart
/// TransactionTypeChip(
///   value: _type,
///   onChanged: (type) => setState(() => _type = type),
/// )
/// ```
class TransactionTypeChip extends StatelessWidget {
  const TransactionTypeChip({
    super.key,
    required this.value,
    required this.onChanged,
    this.types = TransactionType.values,
  });

  /// Tipo selecionado atualmente.
  final TransactionType value;

  /// Callback ao selecionar um tipo diferente.
  final ValueChanged<TransactionType> onChanged;

  /// Tipos exibidos (padrão: todos os 3).
  final List<TransactionType> types;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: types.map((type) {
        final isSelected = type == value;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: ChoiceChip(
            selected: isSelected,
            onSelected: (_) => onChanged(type),
            avatar: Icon(
              type.icon,
              size: 18,
              color: isSelected
                  ? AppColors.on(type.color(context))
                  : type.color(context),
            ),
            label: Text(type.label),
            selectedColor: type.color(context),
            labelStyle: TextStyle(
              color: isSelected
                  ? AppColors.on(type.color(context))
                  : colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
            side: BorderSide(
              color: isSelected ? type.color(context) : colorScheme.outlineVariant,
            ),
            showCheckmark: false,
          ),
        );
      }).toList(),
    );
  }
}
