// lib/features/credit_cards/domain/invoice_payment.dart

/// Identificação da transação que paga uma fatura.
///
/// O id é derivado do cartão e do mês: a mesma fatura não é paga duas vezes,
/// e apagar a transação permite reabrir a fatura certa.
abstract final class InvoicePayment {
  static const _prefix = 'fatura-';
  static final _pattern = RegExp('^$_prefix(.+)-(\\d{4}-\\d{2})\$');

  static String id(String cardId, String yearMonth) =>
      '$_prefix$cardId-$yearMonth';

  /// Cartão e mês da fatura paga por [transactionId], ou null se a
  /// transação não é pagamento de fatura.
  static ({String cardId, String yearMonth})? parse(String transactionId) {
    final m = _pattern.firstMatch(transactionId);
    return m == null ? null : (cardId: m.group(1)!, yearMonth: m.group(2)!);
  }
}
