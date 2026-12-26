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

/// Todas as compras de um cartão, em tempo real.

@ProviderFor(cardTransactions)
final cardTransactionsProvider = CardTransactionsFamily._();

/// Todas as compras de um cartão, em tempo real.

final class CardTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        List<Transaction>,
        Stream<List<Transaction>>>
    with
        $FutureModifier<List<Transaction>>,
        $StreamProvider<List<Transaction>> {
  /// Todas as compras de um cartão, em tempo real.
  CardTransactionsProvider._(
      {required CardTransactionsFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'cardTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$cardTransactionsHash();

  @override
  String toString() {
    return r'cardTransactionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Transaction>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Transaction>> create(Ref ref) {
    final argument = this.argument as String;
    return cardTransactions(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CardTransactionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$cardTransactionsHash() => r'2eb81756de283dfcb7bcb089fd398c06018e1d48';

/// Todas as compras de um cartão, em tempo real.

final class CardTransactionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Transaction>>, String> {
  CardTransactionsFamily._()
      : super(
          retry: null,
          name: r'cardTransactionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Todas as compras de um cartão, em tempo real.

  CardTransactionsProvider call(
    String cardId,
  ) =>
      CardTransactionsProvider._(argument: cardId, from: this);

  @override
  String toString() => r'cardTransactionsProvider';
}

/// Faturas gravadas (as pagas) de um cartão.

@ProviderFor(savedInvoices)
final savedInvoicesProvider = SavedInvoicesFamily._();

/// Faturas gravadas (as pagas) de um cartão.

final class SavedInvoicesProvider extends $FunctionalProvider<
        AsyncValue<List<Invoice>>, List<Invoice>, Stream<List<Invoice>>>
    with $FutureModifier<List<Invoice>>, $StreamProvider<List<Invoice>> {
  /// Faturas gravadas (as pagas) de um cartão.
  SavedInvoicesProvider._(
      {required SavedInvoicesFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'savedInvoicesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$savedInvoicesHash();

  @override
  String toString() {
    return r'savedInvoicesProvider'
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
    return savedInvoices(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SavedInvoicesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$savedInvoicesHash() => r'f74f95b547bd57917abf6c34bcf35e783d3b13a2';

/// Faturas gravadas (as pagas) de um cartão.

final class SavedInvoicesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Invoice>>, String> {
  SavedInvoicesFamily._()
      : super(
          retry: null,
          name: r'savedInvoicesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Faturas gravadas (as pagas) de um cartão.

  SavedInvoicesProvider call(
    String cardId,
  ) =>
      SavedInvoicesProvider._(argument: cardId, from: this);

  @override
  String toString() => r'savedInvoicesProvider';
}

/// Faturas de um cartão, calculadas a partir das compras.

@ProviderFor(watchInvoices)
final watchInvoicesProvider = WatchInvoicesFamily._();

/// Faturas de um cartão, calculadas a partir das compras.

final class WatchInvoicesProvider extends $FunctionalProvider<
    AsyncValue<List<Invoice>>,
    AsyncValue<List<Invoice>>,
    AsyncValue<List<Invoice>>> with $Provider<AsyncValue<List<Invoice>>> {
  /// Faturas de um cartão, calculadas a partir das compras.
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
  $ProviderElement<AsyncValue<List<Invoice>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<List<Invoice>> create(Ref ref) {
    final argument = this.argument as String;
    return watchInvoices(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Invoice>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Invoice>>>(value),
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

String _$watchInvoicesHash() => r'e9f3036b221e7c21b66bbcf1c5412b4383c15baa';

/// Faturas de um cartão, calculadas a partir das compras.

final class WatchInvoicesFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<Invoice>>, String> {
  WatchInvoicesFamily._()
      : super(
          retry: null,
          name: r'watchInvoicesProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Faturas de um cartão, calculadas a partir das compras.

  WatchInvoicesProvider call(
    String cardId,
  ) =>
      WatchInvoicesProvider._(argument: cardId, from: this);

  @override
  String toString() => r'watchInvoicesProvider';
}

/// Compras que entram na fatura [yearMonth] ('YYYY-MM') do cartão.

@ProviderFor(invoiceTransactions)
final invoiceTransactionsProvider = InvoiceTransactionsFamily._();

/// Compras que entram na fatura [yearMonth] ('YYYY-MM') do cartão.

final class InvoiceTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<Transaction>>,
        AsyncValue<List<Transaction>>,
        AsyncValue<List<Transaction>>>
    with $Provider<AsyncValue<List<Transaction>>> {
  /// Compras que entram na fatura [yearMonth] ('YYYY-MM') do cartão.
  InvoiceTransactionsProvider._(
      {required InvoiceTransactionsFamily super.from,
      required (
        String,
        String,
      )
          super.argument})
      : super(
          retry: null,
          name: r'invoiceTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$invoiceTransactionsHash();

  @override
  String toString() {
    return r'invoiceTransactionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Transaction>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<List<Transaction>> create(Ref ref) {
    final argument = this.argument as (
      String,
      String,
    );
    return invoiceTransactions(
      ref,
      argument.$1,
      argument.$2,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Transaction>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<Transaction>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InvoiceTransactionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$invoiceTransactionsHash() =>
    r'f4d4bb2a8bde8f7f94a760cd5f7a40830b82a49e';

/// Compras que entram na fatura [yearMonth] ('YYYY-MM') do cartão.

final class InvoiceTransactionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
            AsyncValue<List<Transaction>>,
            (
              String,
              String,
            )> {
  InvoiceTransactionsFamily._()
      : super(
          retry: null,
          name: r'invoiceTransactionsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Compras que entram na fatura [yearMonth] ('YYYY-MM') do cartão.

  InvoiceTransactionsProvider call(
    String cardId,
    String yearMonth,
  ) =>
      InvoiceTransactionsProvider._(argument: (
        cardId,
        yearMonth,
      ), from: this);

  @override
  String toString() => r'invoiceTransactionsProvider';
}

/// Notifier para operações de criação, edição e exclusão de cartões.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(CreditCardNotifier)
final creditCardProvider = CreditCardNotifierProvider._();

/// Notifier para operações de criação, edição e exclusão de cartões.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class CreditCardNotifierProvider
    extends $NotifierProvider<CreditCardNotifier, AsyncValue<void>> {
  /// Notifier para operações de criação, edição e exclusão de cartões.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  CreditCardNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'creditCardProvider',
          isAutoDispose: false,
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
    r'4b4db52d7484234f066970b72be31ac70ff56fd5';

/// Notifier para operações de criação, edição e exclusão de cartões.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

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
/// Cada parcela vira uma transação com [accountId] vazio; as faturas são
/// calculadas a partir delas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(PurchaseNotifier)
final purchaseProvider = PurchaseNotifierProvider._();

/// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
///
/// Cada parcela vira uma transação com [accountId] vazio; as faturas são
/// calculadas a partir delas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class PurchaseNotifierProvider
    extends $NotifierProvider<PurchaseNotifier, AsyncValue<void>> {
  /// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
  ///
  /// Cada parcela vira uma transação com [accountId] vazio; as faturas são
  /// calculadas a partir delas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  PurchaseNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'purchaseProvider',
          isAutoDispose: false,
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

String _$purchaseNotifierHash() => r'4c13104ad92f94dd356fee389afa88ffc910a250';

/// Notifier para criação de compras no cartão de crédito (com suporte a parcelamento).
///
/// Cada parcela vira uma transação com [accountId] vazio; as faturas são
/// calculadas a partir delas.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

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
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

@ProviderFor(PayInvoiceNotifier)
final payInvoiceProvider = PayInvoiceNotifierProvider._();

/// Notifier para pagamento de fatura de cartão de crédito.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
final class PayInvoiceNotifierProvider
    extends $NotifierProvider<PayInvoiceNotifier, AsyncValue<void>> {
  /// Notifier para pagamento de fatura de cartão de crédito.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.
  PayInvoiceNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'payInvoiceProvider',
          isAutoDispose: false,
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
    r'57e3920f2cce8e701f923d57154ec60a04f2c60a';

/// Notifier para pagamento de fatura de cartão de crédito.
// Vive durante todo o app: descartado no meio de uma gravação, o notifier
// lança exceção, e a tela que o chamou fica parada sem avisar nada.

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
