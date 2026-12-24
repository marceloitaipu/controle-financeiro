// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(categoryRemoteDataSource)
final categoryRemoteDataSourceProvider = CategoryRemoteDataSourceProvider._();

final class CategoryRemoteDataSourceProvider extends $FunctionalProvider<
    CategoryRemoteDataSource,
    CategoryRemoteDataSource,
    CategoryRemoteDataSource> with $Provider<CategoryRemoteDataSource> {
  CategoryRemoteDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'categoryRemoteDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$categoryRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<CategoryRemoteDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CategoryRemoteDataSource create(Ref ref) {
    return categoryRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CategoryRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CategoryRemoteDataSource>(value),
    );
  }
}

String _$categoryRemoteDataSourceHash() =>
    r'cd61fc8bf64981876a7a530913530974cd5c8d92';

@ProviderFor(onboardingRemoteDataSource)
final onboardingRemoteDataSourceProvider =
    OnboardingRemoteDataSourceProvider._();

final class OnboardingRemoteDataSourceProvider extends $FunctionalProvider<
    OnboardingRemoteDataSource,
    OnboardingRemoteDataSource,
    OnboardingRemoteDataSource> with $Provider<OnboardingRemoteDataSource> {
  OnboardingRemoteDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'onboardingRemoteDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$onboardingRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<OnboardingRemoteDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OnboardingRemoteDataSource create(Ref ref) {
    return onboardingRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingRemoteDataSource>(value),
    );
  }
}

String _$onboardingRemoteDataSourceHash() =>
    r'99c8d1d66239765659db387faef6935365cf4d90';

@ProviderFor(onboardingRepository)
final onboardingRepositoryProvider = OnboardingRepositoryProvider._();

final class OnboardingRepositoryProvider extends $FunctionalProvider<
    OnboardingRepository,
    OnboardingRepository,
    OnboardingRepository> with $Provider<OnboardingRepository> {
  OnboardingRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'onboardingRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$onboardingRepositoryHash();

  @$internal
  @override
  $ProviderElement<OnboardingRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OnboardingRepository create(Ref ref) {
    return onboardingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingRepository>(value),
    );
  }
}

String _$onboardingRepositoryHash() =>
    r'cd6f3ab218b474e7749be8f4521eac4150745030';

/// Carrega o status de onboarding do usuário atual.
/// Retorna null se não houver usuário autenticado.

@ProviderFor(onboardingStatus)
final onboardingStatusProvider = OnboardingStatusProvider._();

/// Carrega o status de onboarding do usuário atual.
/// Retorna null se não houver usuário autenticado.

final class OnboardingStatusProvider extends $FunctionalProvider<
        AsyncValue<OnboardingStatus?>,
        OnboardingStatus?,
        FutureOr<OnboardingStatus?>>
    with
        $FutureModifier<OnboardingStatus?>,
        $FutureProvider<OnboardingStatus?> {
  /// Carrega o status de onboarding do usuário atual.
  /// Retorna null se não houver usuário autenticado.
  OnboardingStatusProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'onboardingStatusProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$onboardingStatusHash();

  @$internal
  @override
  $FutureProviderElement<OnboardingStatus?> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<OnboardingStatus?> create(Ref ref) {
    return onboardingStatus(ref);
  }
}

String _$onboardingStatusHash() => r'd2b94ad33eafbc5b6235775e594dfb68f75ca8c4';

/// Estado do onboarding durante as ações (loading, error, data).
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(OnboardingNotifier)
final onboardingProvider = OnboardingNotifierProvider._();

/// Estado do onboarding durante as ações (loading, error, data).
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class OnboardingNotifierProvider
    extends $NotifierProvider<OnboardingNotifier, AsyncValue<void>> {
  /// Estado do onboarding durante as ações (loading, error, data).
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  OnboardingNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'onboardingProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$onboardingNotifierHash();

  @$internal
  @override
  OnboardingNotifier create() => OnboardingNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$onboardingNotifierHash() =>
    r'9c2fbf4a5994e8e0a4b115a578758f775cae13fd';

/// Estado do onboarding durante as ações (loading, error, data).
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

abstract class _$OnboardingNotifier extends $Notifier<AsyncValue<void>> {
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
