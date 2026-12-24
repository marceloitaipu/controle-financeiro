// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(goalRemoteDataSource)
final goalRemoteDataSourceProvider = GoalRemoteDataSourceProvider._();

final class GoalRemoteDataSourceProvider extends $FunctionalProvider<
    GoalRemoteDataSource,
    GoalRemoteDataSource,
    GoalRemoteDataSource> with $Provider<GoalRemoteDataSource> {
  GoalRemoteDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'goalRemoteDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$goalRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<GoalRemoteDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoalRemoteDataSource create(Ref ref) {
    return goalRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoalRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoalRemoteDataSource>(value),
    );
  }
}

String _$goalRemoteDataSourceHash() =>
    r'1158c1e76096fa6541d765b14cc380f8da86d2b8';

@ProviderFor(goalRepository)
final goalRepositoryProvider = GoalRepositoryProvider._();

final class GoalRepositoryProvider
    extends $FunctionalProvider<GoalRepository, GoalRepository, GoalRepository>
    with $Provider<GoalRepository> {
  GoalRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'goalRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$goalRepositoryHash();

  @$internal
  @override
  $ProviderElement<GoalRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoalRepository create(Ref ref) {
    return goalRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoalRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoalRepository>(value),
    );
  }
}

String _$goalRepositoryHash() => r'fcf7fde91fbaf20113f88a2fa8dd26e0de88ebd2';

/// Stream de metas com filtro opcional por status.
///
/// Uso:
/// ```dart
/// ref.watch(watchGoalsProvider(null))                 // todas
/// ref.watch(watchGoalsProvider(GoalStatus.active))    // ativas
/// ```

@ProviderFor(watchGoals)
final watchGoalsProvider = WatchGoalsFamily._();

/// Stream de metas com filtro opcional por status.
///
/// Uso:
/// ```dart
/// ref.watch(watchGoalsProvider(null))                 // todas
/// ref.watch(watchGoalsProvider(GoalStatus.active))    // ativas
/// ```

final class WatchGoalsProvider extends $FunctionalProvider<
        AsyncValue<List<Goal>>, List<Goal>, Stream<List<Goal>>>
    with $FutureModifier<List<Goal>>, $StreamProvider<List<Goal>> {
  /// Stream de metas com filtro opcional por status.
  ///
  /// Uso:
  /// ```dart
  /// ref.watch(watchGoalsProvider(null))                 // todas
  /// ref.watch(watchGoalsProvider(GoalStatus.active))    // ativas
  /// ```
  WatchGoalsProvider._(
      {required WatchGoalsFamily super.from,
      required GoalStatus? super.argument})
      : super(
          retry: null,
          name: r'watchGoalsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchGoalsHash();

  @override
  String toString() {
    return r'watchGoalsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Goal>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Goal>> create(Ref ref) {
    final argument = this.argument as GoalStatus?;
    return watchGoals(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WatchGoalsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchGoalsHash() => r'dae06d1b8b8acba69f01b04abddeec95a1edcc3b';

/// Stream de metas com filtro opcional por status.
///
/// Uso:
/// ```dart
/// ref.watch(watchGoalsProvider(null))                 // todas
/// ref.watch(watchGoalsProvider(GoalStatus.active))    // ativas
/// ```

final class WatchGoalsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Goal>>, GoalStatus?> {
  WatchGoalsFamily._()
      : super(
          retry: null,
          name: r'watchGoalsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Stream de metas com filtro opcional por status.
  ///
  /// Uso:
  /// ```dart
  /// ref.watch(watchGoalsProvider(null))                 // todas
  /// ref.watch(watchGoalsProvider(GoalStatus.active))    // ativas
  /// ```

  WatchGoalsProvider call(
    GoalStatus? status,
  ) =>
      WatchGoalsProvider._(argument: status, from: this);

  @override
  String toString() => r'watchGoalsProvider';
}

/// Notifier responsável por criar, editar, remover e depositar nas metas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(GoalNotifier)
final goalProvider = GoalNotifierProvider._();

/// Notifier responsável por criar, editar, remover e depositar nas metas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class GoalNotifierProvider
    extends $NotifierProvider<GoalNotifier, AsyncValue<void>> {
  /// Notifier responsável por criar, editar, remover e depositar nas metas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  GoalNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'goalProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$goalNotifierHash();

  @$internal
  @override
  GoalNotifier create() => GoalNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$goalNotifierHash() => r'57af3fa406e2a8a712738b23237a2fa58a7174b8';

/// Notifier responsável por criar, editar, remover e depositar nas metas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

abstract class _$GoalNotifier extends $Notifier<AsyncValue<void>> {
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
