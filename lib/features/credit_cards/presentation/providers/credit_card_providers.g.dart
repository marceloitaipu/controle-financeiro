// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_card_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(creditCardRemoteDataSource)
final creditCardRemoteDataSourceProvider =
    CreditCardRemoteDataSourceProvider._();

final class CreditCardRemoteDataSourceProvider extends $FunctionalProvider<
    CreditCardRemoteDataSource,
    CreditCardRemoteDataSource,
    CreditCardRemoteDataSource> with $Provider<CreditCardRemoteDataSource> {
  CreditCardRemoteDataSourceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'creditCardRemoteDataSourceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$creditCardRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<CreditCardRemoteDataSource> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CreditCardRemoteDataSource create(Ref ref) {
    return creditCardRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreditCardRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreditCardRemoteDataSource>(value),
    );
  }
}

String _$creditCardRemoteDataSourceHash() =>
    r'74879d5d3d6dc5f817c11d67c0f0865ebb867f9a';

@ProviderFor(creditCardRepository)
final creditCardRepositoryProvider = CreditCardRepositoryProvider._();

final class CreditCardRepositoryProvider extends $FunctionalProvider<
    CreditCardRepository,
    CreditCardRepository,
    CreditCardRepository> with $Provider<CreditCardRepository> {
  CreditCardRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'creditCardRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$creditCardRepositoryHash();

  @$internal
  @override
  $ProviderElement<CreditCardRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CreditCardRepository create(Ref ref) {
    return creditCardRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreditCardRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreditCardRepository>(value),
    );
  }
}

String _$creditCardRepositoryHash() =>
    r'43a994415ecc0bf56e2a251cdecf4d98c07af3aa';

@ProviderFor(watchCreditCards)
final watchCreditCardsProvider = WatchCreditCardsProvider._();

final class WatchCreditCardsProvider extends $FunctionalProvider<
        AsyncValue<List<CreditCard>>,
        List<CreditCard>,
        Stream<List<CreditCard>>>
    with $FutureModifier<List<CreditCard>>, $StreamProvider<List<CreditCard>> {
  WatchCreditCardsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'watchCreditCardsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchCreditCardsHash();

  @$internal
  @override
  $StreamProviderElement<List<CreditCard>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<CreditCard>> create(Ref ref) {
    return watchCreditCards(ref);
  }
}

String _$watchCreditCardsHash() => r'3c25d188763d28f8feb5012b9af3ff1b8c844544';

@ProviderFor(watchInvoices)
final watchInvoicesProvider = WatchInvoicesFamily._();

final class WatchInvoicesProvider extends $FunctionalProvider<
        AsyncValue<List<Invoice>>, List<Invoice>, Stream<List<Invoice>>>
    with $FutureModifier<List<Invoice>>, $StreamProvider<List<Invoice>> {
  WatchInvoicesProvider._(
      {required WatchInvoicesFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'watchInvoicesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$watchInvoicesHash();

  @override
  String toString() {
    return r'watchInvoicesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Invoice>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Invoice>> create(Ref ref) {
    final argument = this.argument as String;
    return watchInvoices(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WatchInvoicesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchInvoicesHash() => r'2578e6def6f49fb77b6dd65a475b96a1aa9de9c2';

final class WatchInvoicesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Invoice>>, String> {
  WatchInvoicesFamily._()
      : super(
          retry: null,
          name: r'watchInvoicesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  WatchInvoicesProvider call(
    String cardId,
  ) =>
      WatchInvoicesProvider._(argument: cardId, from: this);

  @override
  String toString() => r'watchInvoicesProvider';
}

/// Notifier para operações de criação, edição e exclusão de cartões.

@ProviderFor(CreditCardNotifier)
final creditCardProvider = CreditCardNotifierProvider._();

/// Notifier para operações de criação, edição e exclusão de cartões.
final class CreditCardNotifierProvider
    extends $NotifierProvider<CreditCardNotifier, AsyncValue<void>> {
  /// Notifier para operações de criação, edição e exclusão de cartões.
  CreditCardNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'creditCardProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$creditCardNotifierHash();

  @$internal
  @override
  CreditCardNotifier create() => CreditCardNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$creditCardNotifierHash() =>
    r'2e0206a467da4d0a08a875582e648007694d4028';

/// Notifier para operações de criação, edição e exclusão de cartões.

abstract class _$CreditCardNotifier extends $Notifier<AsyncValue<void>> {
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

/// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
///
/// Para cada parcela, cria uma transação com [accountId] vazio e atualiza o
/// total da fatura do mês correspondente de forma atômica.

@ProviderFor(PurchaseNotifier)
final purchaseProvider = PurchaseNotifierProvider._();

/// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
///
/// Para cada parcela, cria uma transação com [accountId] vazio e atualiza o
/// total da fatura do mês correspondente de forma atômica.
final class PurchaseNotifierProvider
    extends $NotifierProvider<PurchaseNotifier, AsyncValue<void>> {
  /// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
  ///
  /// Para cada parcela, cria uma transação com [accountId] vazio e atualiza o
  /// total da fatura do mês correspondente de forma atômica.
  PurchaseNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'purchaseProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$purchaseNotifierHash();

  @$internal
  @override
  PurchaseNotifier create() => PurchaseNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$purchaseNotifierHash() => r'7b2f395a2462689fc6f840e0374ca522bd4f3bc2';

/// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
///
/// Para cada parcela, cria uma transação com [accountId] vazio e atualiza o
/// total da fatura do mês correspondente de forma atômica.

abstract class _$PurchaseNotifier extends $Notifier<AsyncValue<void>> {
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

/// Notifier para pagamento de fatura de cartão de crédito.
///
/// 1. Cria uma transação de despesa na conta de pagamento.
/// 2. Marca a fatura como paga com o ID da transação criada.

@ProviderFor(PayInvoiceNotifier)
final payInvoiceProvider = PayInvoiceNotifierProvider._();

/// Notifier para pagamento de fatura de cartão de crédito.
///
/// 1. Cria uma transação de despesa na conta de pagamento.
/// 2. Marca a fatura como paga com o ID da transação criada.
final class PayInvoiceNotifierProvider
    extends $NotifierProvider<PayInvoiceNotifier, AsyncValue<void>> {
  /// Notifier para pagamento de fatura de cartão de crédito.
  ///
  /// 1. Cria uma transação de despesa na conta de pagamento.
  /// 2. Marca a fatura como paga com o ID da transação criada.
  PayInvoiceNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'payInvoiceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$payInvoiceNotifierHash();

  @$internal
  @override
  PayInvoiceNotifier create() => PayInvoiceNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$payInvoiceNotifierHash() =>
    r'6e39386a78d4eb962839e8e8dc9c6b5729454dba';

/// Notifier para pagamento de fatura de cartão de crédito.
///
/// 1. Cria uma transação de despesa na conta de pagamento.
/// 2. Marca a fatura como paga com o ID da transação criada.

abstract class _$PayInvoiceNotifier extends $Notifier<AsyncValue<void>> {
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
