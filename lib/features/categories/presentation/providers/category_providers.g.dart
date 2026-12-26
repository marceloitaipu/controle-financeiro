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

@ProviderFor(subcategoryDataSource)
final subcategoryDataSourceProvider = SubcategoryDataSourceProvider._();

final class SubcategoryDataSourceProvider extends $FunctionalProvider<
    SubcategoryDataSource,
    SubcategoryDataSource,
    SubcategoryDataSource> with $Provider<SubcategoryDataSource> {
  SubcategoryDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'subcategoryDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$subcategoryDataSourceHash();

  @$internal
  @override
  $ProviderElement<SubcategoryDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SubcategoryDataSource create(Ref ref) {
    return subcategoryDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubcategoryDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubcategoryDataSource>(value),
    );
  }
}

String _$subcategoryDataSourceHash() =>
    r'be6f6a47e03bcbf1fb0e2f4ed63e06042cc56d54';

/// Todas as subcategorias do usuário, inclusive arquivadas, em ordem.

@ProviderFor(watchSubcategories)
final watchSubcategoriesProvider = WatchSubcategoriesProvider._();

/// Todas as subcategorias do usuário, inclusive arquivadas, em ordem.

final class WatchSubcategoriesProvider extends $FunctionalProvider<
        AsyncValue<List<Subcategory>>,
        List<Subcategory>,
        Stream<List<Subcategory>>>
    with
        $FutureModifier<List<Subcategory>>,
        $StreamProvider<List<Subcategory>> {
  /// Todas as subcategorias do usuário, inclusive arquivadas, em ordem.
  WatchSubcategoriesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'watchSubcategoriesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchSubcategoriesHash();

  @$internal
  @override
  $StreamProviderElement<List<Subcategory>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Subcategory>> create(Ref ref) {
    return watchSubcategories(ref);
  }
}

String _$watchSubcategoriesHash() =>
    r'0b46951f8b3f5a47bf3f3835b0a55ec12823c9ec';

/// Categorias e subcategorias por id, para mostrar nomes, ícones e cores.
/// Enquanto carrega, o que falta fica de fora.

@ProviderFor(categoryLookup)
final categoryLookupProvider = CategoryLookupProvider._();

/// Categorias e subcategorias por id, para mostrar nomes, ícones e cores.
/// Enquanto carrega, o que falta fica de fora.

final class CategoryLookupProvider
    extends $FunctionalProvider<CategoryLookup, CategoryLookup, CategoryLookup>
    with $Provider<CategoryLookup> {
  /// Categorias e subcategorias por id, para mostrar nomes, ícones e cores.
  /// Enquanto carrega, o que falta fica de fora.
  CategoryLookupProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'categoryLookupProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$categoryLookupHash();

  @$internal
  @override
  $ProviderElement<CategoryLookup> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CategoryLookup create(Ref ref) {
    return categoryLookup(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CategoryLookup value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CategoryLookup>(value),
    );
  }
}

String _$categoryLookupHash() => r'3c515981185fac994d7209502f353f8b25c4c4a0';

@ProviderFor(subcategorySetup)
final subcategorySetupProvider = SubcategorySetupProvider._();

final class SubcategorySetupProvider extends $FunctionalProvider<
    SubcategorySetup,
    SubcategorySetup,
    SubcategorySetup> with $Provider<SubcategorySetup> {
  SubcategorySetupProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'subcategorySetupProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$subcategorySetupHash();

  @$internal
  @override
  $ProviderElement<SubcategorySetup> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SubcategorySetup create(Ref ref) {
    return subcategorySetup(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubcategorySetup value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubcategorySetup>(value),
    );
  }
}

String _$subcategorySetupHash() => r'691d1dfff19c3a6e933f5545e4fc1ba67430e1c4';

/// Se as subcategorias sugeridas já foram adicionadas.

@ProviderFor(subcategorySetupDone)
final subcategorySetupDoneProvider = SubcategorySetupDoneProvider._();

/// Se as subcategorias sugeridas já foram adicionadas.

final class SubcategorySetupDoneProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Se as subcategorias sugeridas já foram adicionadas.
  SubcategorySetupDoneProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'subcategorySetupDoneProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$subcategorySetupDoneHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return subcategorySetupDone(ref);
  }
}

String _$subcategorySetupDoneHash() =>
    r'264b5ca20b927cafcb2da62fd534542dc22cceab';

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

String _$categoryNotifierHash() => r'03ab14de97ff3c9b6f5283113f20f251078e5a46';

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
