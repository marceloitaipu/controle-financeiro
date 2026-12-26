// lib/features/categories/presentation/widgets/managed_list.dart

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import 'category_icon_box.dart';

/// Categoria ou subcategoria numa [ManagedList].
typedef ManagedItem = ({
  String id,
  String name,
  String? subtitle,
  IconData icon,
  Color color,
  bool isArchived,
  bool canDelete,
});

enum _Action { edit, archive, delete }

/// Lista para ordenar, editar, arquivar e excluir categorias ou
/// subcategorias. As arquivadas ficam numa seção recolhida no fim.
class ManagedList extends StatelessWidget {
  const ManagedList({
    super.key,
    required this.items,
    required this.emptyText,
    required this.onEdit,
    required this.onArchive,
    required this.onDelete,
    required this.onReorder,
    this.onTap,
    this.header,
  });

  final List<ManagedItem> items;
  final String emptyText;
  final Widget? header;
  final ValueChanged<String>? onTap;
  final ValueChanged<String> onEdit;

  /// Arquiva (true) ou reativa (false). Retorna o erro, se houver.
  final Future<String?> Function(String id, bool archived) onArchive;

  /// Exclui. Retorna o erro, se houver.
  final Future<String?> Function(String id) onDelete;

  /// Recebe os ids das ativas na nova ordem. Retorna o erro, se houver.
  final Future<String?> Function(List<String> ids) onReorder;

  Future<void> _run(
    BuildContext context,
    Future<String?> action, {
    String? done,
  }) async {
    final error = await action;
    if (!context.mounted) return;
    if (error != null) {
      AppSnackBar.error(context, error);
    } else if (done != null) {
      AppSnackBar.success(context, done);
    }
  }

  Future<void> _onAction(
    BuildContext context,
    ManagedItem item,
    _Action action,
  ) async {
    switch (action) {
      case _Action.edit:
        onEdit(item.id);
      case _Action.archive:
        await _run(
          context,
          onArchive(item.id, !item.isArchived),
          done: item.isArchived
              ? '"${item.name}" reativada.'
              : '"${item.name}" arquivada. Os lançamentos continuam com ela.',
        );
      case _Action.delete:
        final confirmed = await AppDialog.confirm(
          context,
          title: 'Excluir "${item.name}"?',
          message: 'Só é possível excluir o que nunca foi usado.',
          confirmLabel: 'Excluir',
          isDestructive: true,
        );
        if (confirmed != true || !context.mounted) return;
        await _run(context, onDelete(item.id));
    }
  }

  Widget _tile(BuildContext context, ManagedItem item, {int? index}) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      key: ValueKey(item.id),
      leading: Opacity(
        opacity: item.isArchived ? 0.5 : 1,
        child: CategoryIconBox(icon: item.icon, color: item.color),
      ),
      title: Text(
        item.name,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: item.isArchived ? colors.onSurfaceVariant : null,
        ),
      ),
      subtitle: item.subtitle == null ? null : Text(item.subtitle!),
      onTap: onTap == null ? () => onEdit(item.id) : () => onTap!(item.id),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PopupMenuButton<_Action>(
            tooltip: 'Opções de ${item.name}',
            onSelected: (a) => _onAction(context, item, a),
            itemBuilder: (_) => [
              const PopupMenuItem(value: _Action.edit, child: Text('Editar')),
              PopupMenuItem(
                value: _Action.archive,
                child: Text(item.isArchived ? 'Reativar' : 'Arquivar'),
              ),
              if (item.canDelete)
                const PopupMenuItem(
                  value: _Action.delete,
                  child: Text('Excluir'),
                ),
            ],
          ),
          if (index != null)
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Icon(
                  Icons.drag_handle_rounded,
                  color: colors.onSurfaceVariant,
                  semanticLabel: 'Arrastar para ordenar',
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = [
      for (final i in items)
        if (!i.isArchived) i
    ];
    final archived = [
      for (final i in items)
        if (i.isArchived) i
    ];
    final colors = Theme.of(context).colorScheme;

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      // Espaço para o botão flutuante.
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 88),
      header: header,
      itemCount: active.length,
      itemBuilder: (context, i) => _tile(context, active[i], index: i),
      onReorderItem: (from, to) {
        final ids = [for (final i in active) i.id];
        ids.insert(to, ids.removeAt(from));
        _run(context, onReorder(ids));
      },
      footer: Column(
        children: [
          if (active.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl3),
              child: Text(
                emptyText,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          if (archived.isNotEmpty)
            ExpansionTile(
              leading: const Icon(Icons.archive_outlined),
              title: Text('Arquivadas (${archived.length})'),
              shape: const Border(),
              children: [for (final i in archived) _tile(context, i)],
            ),
        ],
      ),
    );
  }
}
