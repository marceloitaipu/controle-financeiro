// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Repositório de categorias com escopo no usuário autenticado.

@ProviderFor(categoryRepository)
final categoryRepositoryProvider = CategoryRepositoryProvider._();

/// Repositório de categorias com escopo no usuário autenticado.

final class CategoryRepositoryProvider extends $FunctionalProvider<
    CategoryRepository,
    CategoryRepository,
    CategoryRepository> with $Provider<CategoryRepository> {
  /// Repositório de categorias com escopo no usuário autenticado.
  CategoryRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'categoryRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$categoryRepositoryHash();

  @$internal
  @override
  $ProviderElement<CategoryRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CategoryRepository create(Ref ref) {
    return categoryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CategoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CategoryRepository>(value),
    );
  }
}

String _$categoryRepositoryHash() =>
    r'2813bcc5f924412b9a1ec94f00427ed8ce2daff2';

/// Stream de categorias do usuário com filtro opcional por tipo.
///
/// Uso:
/// ```dart
/// ref.watch(watchCategoriesProvider(null))           // todas
/// ref.watch(watchCategoriesProvider(CategoryType.expense)) // despesas
/// ```

@ProviderFor(watchCategories)
final watchCategoriesProvider = WatchCategoriesFamily._();

/// Stream de categorias do usuário com filtro opcional por tipo.
///
/// Uso:
/// ```dart
/// ref.watch(watchCategoriesProvider(null))           // todas
/// ref.watch(watchCategoriesProvider(CategoryType.expense)) // despesas
/// ```

final class WatchCategoriesProvider extends $FunctionalProvider<
        AsyncValue<List<Category>>, List<Category>, Stream<List<Category>>>
    with $FutureModifier<List<Category>>, $StreamProvider<List<Category>> {
  /// Stream de categorias do usuário com filtro opcional por tipo.
  ///
  /// Uso:
  /// ```dart
  /// ref.watch(watchCategoriesProvider(null))           // todas
  /// ref.watch(watchCategoriesProvider(CategoryType.expense)) // despesas
  /// ```
  WatchCategoriesProvider._(
      {required WatchCategoriesFamily super.from,
      required CategoryType? super.argument})
      : super(
          retry: null,
          name: r'watchCategoriesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchCategoriesHash();

  @override
  String toString() {
    return r'watchCategoriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Category>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Category>> create(Ref ref) {
    final argument = this.argument as CategoryType?;
    return watchCategories(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WatchCategoriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchCategoriesHash() => r'd26b72620d0b0ce35c34a5408f57c52d365da784';

/// Stream de categorias do usuário com filtro opcional por tipo.
///
/// Uso:
/// ```dart
/// ref.watch(watchCategoriesProvider(null))           // todas
/// ref.watch(watchCategoriesProvider(CategoryType.expense)) // despesas
/// ```

final class WatchCategoriesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Category>>, CategoryType?> {
  WatchCategoriesFamily._()
      : super(
          retry: null,
          name: r'watchCategoriesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Stream de categorias do usuário com filtro opcional por tipo.
  ///
  /// Uso:
  /// ```dart
  /// ref.watch(watchCategoriesProvider(null))           // todas
  /// ref.watch(watchCategoriesProvider(CategoryType.expense)) // despesas
  /// ```

  WatchCategoriesProvider call(
    CategoryType? type,
  ) =>
      WatchCategoriesProvider._(argument: type, from: this);

  @override
  String toString() => r'watchCategoriesProvider';
}

/// Notifier responsável por criar, editar e remover categorias.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(CategoryNotifier)
final categoryProvider = CategoryNotifierProvider._();

/// Notifier responsável por criar, editar e remover categorias.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class CategoryNotifierProvider
    extends $NotifierProvider<CategoryNotifier, AsyncValue<void>> {
  /// Notifier responsável por criar, editar e remover categorias.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  CategoryNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'categoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$categoryNotifierHash();

  @$internal
  @override
  CategoryNotifier create() => CategoryNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$categoryNotifierHash() => r'41eb315582feeb7c847b35222aacefcee278b419';

/// Notifier responsável por criar, editar e remover categorias.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

abstract class _$CategoryNotifier extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
        AsyncValue<void>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
