// lib/features/categories/presentation/pages/categories_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/category.dart';
import '../providers/category_providers.dart';
import '../widgets/managed_list.dart';

/// Tela de gestão de categorias, com uma aba para despesas e outra para
/// receitas. Tocar numa categoria abre as subcategorias dela.
class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorias'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.arrow_downward_rounded),
              text: 'Despesas',
            ),
            Tab(
              icon: Icon(Icons.arrow_upward_rounded),
              text: 'Receitas',
            ),
          ],
          indicatorColor: colorScheme.primary,
          labelColor: colorScheme.primary,
          unselectedLabelColor: colorScheme.onSurfaceVariant,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _CategoryTab(type: CategoryType.expense),
          _CategoryTab(type: CategoryType.income),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final type = _tabController.index == 0
              ? CategoryType.expense
              : CategoryType.income;
          context.pushNamed(
            AppRoutes.categoryNewName,
            extra: type,
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova categoria'),
      ),
    );
  }
}

// ── Aba de categorias ─────────────────────────────────────────────────────────

class _CategoryTab extends ConsumerWidget {
  const _CategoryTab({required this.type});
  final CategoryType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(watchCategoriesProvider(type));
    final lookup = ref.watch(categoryLookupProvider);
    final notifier = ref.read(categoryProvider.notifier);

    String subtitle(Category c) {
      final count = lookup.of(c.id).where((s) => !s.isArchived).length;
      return switch (count) {
        0 => 'Sem subcategorias',
        1 => '1 subcategoria',
        _ => '$count subcategorias',
      };
    }

    return categoriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: Text(
          'Erro ao carregar categorias.',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      data: (categories) {
        Category byId(String id) => categories.firstWhere((c) => c.id == id);
        String? error(bool ok) {
          if (ok) return null;
          final e = ref.read(categoryProvider).error;
          return e is Failure ? e.message : 'Não foi possível salvar.';
        }

        return ManagedList(
          header:
              type == CategoryType.expense ? const _SuggestionsBanner() : null,
          items: [
            for (final c in categories)
              (
                id: c.id,
                name: c.name,
                subtitle: subtitle(c),
                icon: c.icon,
                color: c.color,
                isArchived: c.isArchived,
                canDelete: !c.isDefault,
              ),
          ],
          emptyText: 'Nenhuma categoria ativa.',
          onTap: (id) => context.push(AppRoutes.categoryDetailPath(id)),
          onEdit: (id) => context.pushNamed(
            AppRoutes.categoryNewName,
            extra: byId(id),
          ),
          onArchive: (id, archived) async =>
              error(await notifier.setArchived(byId(id), archived)),
          onDelete: (id) async => error(await notifier.deleteCategory(id)),
          onReorder: (ids) async => error(await notifier.reorder(ids)),
        );
      },
    );
  }
}

/// Convite para adicionar as subcategorias sugeridas, até elas entrarem.
class _SuggestionsBanner extends ConsumerWidget {
  const _SuggestionsBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(subcategorySetupDoneProvider).value ?? true) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Material(
        color: context.palette.info.withValues(alpha: 0.12),
        borderRadius: AppRadius.cardRadius,
        child: ListTile(
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.cardRadius,
          ),
          leading: Icon(
            Icons.account_tree_outlined,
            color: context.palette.info,
          ),
          title: const Text('Adicionar subcategorias sugeridas'),
          subtitle: const Text('Com backup antes e conferência depois.'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(AppRoutes.subcategorySetup),
        ),
      ),
    );
  }
}
