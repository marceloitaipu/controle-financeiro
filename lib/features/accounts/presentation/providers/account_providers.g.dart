// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(accountRemoteDataSource)
final accountRemoteDataSourceProvider = AccountRemoteDataSourceProvider._();

final class AccountRemoteDataSourceProvider extends $FunctionalProvider<
    AccountRemoteDataSource,
    AccountRemoteDataSource,
    AccountRemoteDataSource> with $Provider<AccountRemoteDataSource> {
  AccountRemoteDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'accountRemoteDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$accountRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<AccountRemoteDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccountRemoteDataSource create(Ref ref) {
    return accountRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountRemoteDataSource>(value),
    );
  }
}

String _$accountRemoteDataSourceHash() =>
    r'23447365fe208c3f8d14ec1eec90ce0e97f87c45';

@ProviderFor(accountRepository)
final accountRepositoryProvider = AccountRepositoryProvider._();

final class AccountRepositoryProvider extends $FunctionalProvider<
    AccountRepository,
    AccountRepository,
    AccountRepository> with $Provider<AccountRepository> {
  AccountRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'accountRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$accountRepositoryHash();

  @$internal
  @override
  $ProviderElement<AccountRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccountRepository create(Ref ref) {
    return accountRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountRepository>(value),
    );
  }
}

String _$accountRepositoryHash() => r'273f1e65676c549ab9ea91ea31a6fb2bc033fb66';

/// Stream de todas as contas do usuário, ordenadas por nome.

@ProviderFor(watchAccounts)
final watchAccountsProvider = WatchAccountsProvider._();

/// Stream de todas as contas do usuário, ordenadas por nome.

final class WatchAccountsProvider extends $FunctionalProvider<
        AsyncValue<List<Account>>, List<Account>, Stream<List<Account>>>
    with $FutureModifier<List<Account>>, $StreamProvider<List<Account>> {
  /// Stream de todas as contas do usuário, ordenadas por nome.
  WatchAccountsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'watchAccountsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchAccountsHash();

  @$internal
  @override
  $StreamProviderElement<List<Account>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Account>> create(Ref ref) {
    return watchAccounts(ref);
  }
}

String _$watchAccountsHash() => r'5a86be121326eb18a9d266f220e018571a2eb0cb';

/// Saldo total de todas as contas marcadas como [includeInTotal].
/// Derivado do stream de contas — atualiza automaticamente.

@ProviderFor(totalBalance)
final totalBalanceProvider = TotalBalanceProvider._();

/// Saldo total de todas as contas marcadas como [includeInTotal].
/// Derivado do stream de contas — atualiza automaticamente.

final class TotalBalanceProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Saldo total de todas as contas marcadas como [includeInTotal].
  /// Derivado do stream de contas — atualiza automaticamente.
  TotalBalanceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'totalBalanceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$totalBalanceHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return totalBalance(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$totalBalanceHash() => r'd216f0ad043b73949485ebbbc09bcf7f1b67ba92';

/// Notifier para criação, edição e exclusão de contas.
///
/// Estado: [AsyncValue<void>] — AsyncData = idle, AsyncLoading = em progresso,
/// AsyncError = falha com mensagem da [Failure].
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(AccountNotifier)
final accountProvider = AccountNotifierProvider._();

/// Notifier para criação, edição e exclusão de contas.
///
/// Estado: [AsyncValue<void>] — AsyncData = idle, AsyncLoading = em progresso,
/// AsyncError = falha com mensagem da [Failure].
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class AccountNotifierProvider
    extends $NotifierProvider<AccountNotifier, AsyncValue<void>> {
  /// Notifier para criação, edição e exclusão de contas.
  ///
  /// Estado: [AsyncValue<void>] — AsyncData = idle, AsyncLoading = em progresso,
  /// AsyncError = falha com mensagem da [Failure].
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  AccountNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'accountProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$accountNotifierHash();

  @$internal
  @override
  AccountNotifier create() => AccountNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$accountNotifierHash() => r'e56da7abf21f21e6496693ecbae76f71948b4c24';

/// Notifier para criação, edição e exclusão de contas.
///
/// Estado: [AsyncValue<void>] — AsyncData = idle, AsyncLoading = em progresso,
/// AsyncError = falha com mensagem da [Failure].
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

abstract class _$AccountNotifier extends $Notifier<AsyncValue<void>> {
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

/// Conta [id] em tempo real; null quando ela não existe.

@ProviderFor(accountById)
final accountByIdProvider = AccountByIdFamily._();

/// Conta [id] em tempo real; null quando ela não existe.

final class AccountByIdProvider extends $FunctionalProvider<
    AsyncValue<Account?>,
    AsyncValue<Account?>,
    AsyncValue<Account?>> with $Provider<AsyncValue<Account?>> {
  /// Conta [id] em tempo real; null quando ela não existe.
  AccountByIdProvider._(
      {required AccountByIdFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'accountByIdProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$accountByIdHash();

  @override
  String toString() {
    return r'accountByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Account?>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<Account?> create(Ref ref) {
    final argument = this.argument as String;
    return accountById(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Account?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Account?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AccountByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$accountByIdHash() => r'2f2e42cf85f6e3c0d119172d7fb8834520770598';

/// Conta [id] em tempo real; null quando ela não existe.

final class AccountByIdFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Account?>, String> {
  AccountByIdFamily._()
      : super(
          retry: null,
          name: r'accountByIdProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Conta [id] em tempo real; null quando ela não existe.

  AccountByIdProvider call(
    String id,
  ) =>
      AccountByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'accountByIdProvider';
}
