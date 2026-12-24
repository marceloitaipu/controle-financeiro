// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_pay_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Dia de hoje (meia-noite). Muda sozinho na virada do dia e quando o app
/// volta para a tela em outro dia.

@ProviderFor(today)
final todayProvider = TodayProvider._();

/// Dia de hoje (meia-noite). Muda sozinho na virada do dia e quando o app
/// volta para a tela em outro dia.

final class TodayProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// Dia de hoje (meia-noite). Muda sozinho na virada do dia e quando o app
  /// volta para a tela em outro dia.
  TodayProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'todayProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$todayHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return today(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$todayHash() => r'a30ad23d52b14b4d5c90bd8a40b6efdc09f5288b';

/// Pendentes marcadas para virar pagas na data.

@ProviderFor(autoCompleteTransactions)
final autoCompleteTransactionsProvider = AutoCompleteTransactionsProvider._();

/// Pendentes marcadas para virar pagas na data.

final class AutoCompleteTransactionsProvider extends $FunctionalProvider<
        AsyncValue<List<TransactionModel>>,
        List<TransactionModel>,
        Stream<List<TransactionModel>>>
    with
        $FutureModifier<List<TransactionModel>>,
        $StreamProvider<List<TransactionModel>> {
  /// Pendentes marcadas para virar pagas na data.
  AutoCompleteTransactionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'autoCompleteTransactionsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$autoCompleteTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<TransactionModel>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<TransactionModel>> create(Ref ref) {
    return autoCompleteTransactions(ref);
  }
}

String _$autoCompleteTransactionsHash() =>
    r'81888f328222907d5167d56c3a38482b0d133e7a';

/// Marca como pago, quando a data chega, o que o banco paga sozinho: contas
/// fixas em débito automático ou programadas, e transações pendentes com
/// "Marcar como paga na data".
///
/// Roda com o app aberto: ao abrir, na virada do dia e quando algo muda. O
/// que venceu com o app fechado é lançado na próxima abertura, com a data do
/// vencimento. Deve ser observado na raiz do app.

@ProviderFor(autoPay)
final autoPayProvider = AutoPayProvider._();

/// Marca como pago, quando a data chega, o que o banco paga sozinho: contas
/// fixas em débito automático ou programadas, e transações pendentes com
/// "Marcar como paga na data".
///
/// Roda com o app aberto: ao abrir, na virada do dia e quando algo muda. O
/// que venceu com o app fechado é lançado na próxima abertura, com a data do
/// vencimento. Deve ser observado na raiz do app.

final class AutoPayProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Marca como pago, quando a data chega, o que o banco paga sozinho: contas
  /// fixas em débito automático ou programadas, e transações pendentes com
  /// "Marcar como paga na data".
  ///
  /// Roda com o app aberto: ao abrir, na virada do dia e quando algo muda. O
  /// que venceu com o app fechado é lançado na próxima abertura, com a data do
  /// vencimento. Deve ser observado na raiz do app.
  AutoPayProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'autoPayProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$autoPayHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return autoPay(ref);
  }
}

String _$autoPayHash() => r'9b424cbe9ebf786181225ee35fe46b3c99da6e2b';
