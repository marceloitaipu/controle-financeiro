// lib/features/categories/presentation/pages/subcategories_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/subcategory.dart';
import '../providers/category_providers.dart';
import '../widgets/managed_list.dart';
import '../widgets/subcategory_error.dart';

/// Subcategorias de uma categoria: criar, editar, ordenar e arquivar.
class SubcategoriesPage extends ConsumerWidget {
  const SubcategoriesPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookup = ref.watch(categoryLookupProvider);
    final category = lookup.category(categoryId);
    if (category == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Subcategorias')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final subcategories = ref.watch(watchSubcategoriesProvider);
    final source = ref.read(subcategoryDataSourceProvider);

    void openForm([Subcategory? sub]) => context.pushNamed(
          AppRoutes.categoryNewName,
          extra: (parent: category, subcategory: sub),
        );

    Future<String?> attempt(Future<void> action) async {
      try {
        await action;
        return null;
      } on AppException catch (e) {
        return e.message;
      } catch (e, st) {
        AppLogger.error('Subcategorias', e, st);
        return 'Não foi possível salvar.';
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar categoria',
            onPressed: () => context.pushNamed(
              AppRoutes.categoryNewName,
              extra: category,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova subcategoria'),
      ),
      body: subcategories.hasError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  subcategoryErrorText(subcategories.error),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ManagedList(
              items: [
                for (final s in lookup.of(categoryId))
                  (
                    id: s.id,
                    name: s.name,
                    subtitle: null,
                    icon: s.icon,
                    color: s.colorIn(category),
                    isArchived: s.isArchived,
                    canDelete: true,
                  ),
              ],
              emptyText: 'Nenhuma subcategoria ativa em ${category.name}.',
              onEdit: (id) => openForm(lookup.subcategory(id)),
              onArchive: (id, archived) =>
                  attempt(source.setArchived(id, archived)),
              onDelete: (id) => attempt(source.delete(id)),
              onReorder: (ids) => attempt(source.reorder(ids)),
            ),
    );
  }
}
