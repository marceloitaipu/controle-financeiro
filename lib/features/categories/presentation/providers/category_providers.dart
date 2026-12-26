// lib/features/categories/presentation/providers/category_providers.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/firebase_providers.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../data/datasources/subcategory_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/subcategory_setup.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/subcategory.dart';
import '../../domain/repositories/category_repository.dart';

part 'category_providers.g.dart';

// ── Repositório ────────────────────────────────────────────────────────────

/// Repositório de categorias com escopo no usuário autenticado.
@Riverpod(keepAlive: true)
CategoryRepository categoryRepository(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  return CategoryRepositoryImpl(
    ref.watch(categoryRemoteDataSourceProvider),
    userId,
  );
}

// ── Stream de categorias ───────────────────────────────────────────────────

/// Stream de categorias do usuário com filtro opcional por tipo.
///
/// Uso:
/// ```dart
/// ref.watch(watchCategoriesProvider(null))           // todas
/// ref.watch(watchCategoriesProvider(CategoryType.expense)) // despesas
/// ```
@riverpod
Stream<List<Category>> watchCategories(Ref ref, CategoryType? type) {
  return ref.watch(categoryRepositoryProvider).watchCategories(type: type);
}

// ── Subcategorias ──────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
SubcategoryDataSource subcategoryDataSource(Ref ref) => SubcategoryDataSource(
      ref.watch(firebaseFirestoreProvider),
      ref.watch(currentUserIdProvider),
    );

/// Todas as subcategorias do usuário, inclusive arquivadas, em ordem.
@riverpod
Stream<List<Subcategory>> watchSubcategories(Ref ref) =>
    ref.watch(subcategoryDataSourceProvider).watchAll();

/// Categorias e subcategorias por id, para mostrar nomes, ícones e cores.
/// Enquanto carrega, o que falta fica de fora.
@riverpod
CategoryLookup categoryLookup(Ref ref) => CategoryLookup(
      ref.watch(watchCategoriesProvider(null)).value ?? const [],
      ref.watch(watchSubcategoriesProvider).value ?? const [],
    );

@Riverpod(keepAlive: true)
SubcategorySetup subcategorySetup(Ref ref) => SubcategorySetup(
      ref.watch(firebaseFirestoreProvider),
      ref.watch(currentUserIdProvider),
    );

/// Se as subcategorias sugeridas já foram adicionadas.
@riverpod
Stream<bool> subcategorySetupDone(Ref ref) =>
    ref.watch(subcategorySetupProvider).watchDone();

// ── CRUD ───────────────────────────────────────────────────────────────────

/// Notifier responsável por criar, editar e remover categorias.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
@Riverpod(keepAlive: true)
class CategoryNotifier extends _$CategoryNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> createCategory(Category category) async {
    state = const AsyncLoading();
    final result =
        await ref.read(categoryRepositoryProvider).createCategory(category);
    return result.fold(
      (failure) {
        state = AsyncError(failure, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }

  Future<bool> updateCategory(Category category) async {
    state = const AsyncLoading();
    final result =
        await ref.read(categoryRepositoryProvider).updateCategory(category);
    return result.fold(
      (failure) {
        state = AsyncError(failure, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }

  /// Arquiva ou reativa. Os lançamentos da categoria não mudam.
  Future<bool> setArchived(Category category, bool archived) =>
      updateCategory(category.copyWith(isArchived: archived));

  Future<bool> reorder(List<String> ids) async {
    final result =
        await ref.read(categoryRepositoryProvider).reorderCategories(ids);
    return result.isRight();
  }

  Future<bool> deleteCategory(String id) async {
    state = const AsyncLoading();
    final result =
        await ref.read(categoryRepositoryProvider).deleteCategory(id);
    return result.fold(
      (failure) {
        state = AsyncError(failure, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }
}
