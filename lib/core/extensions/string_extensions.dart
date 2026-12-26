// lib/core/extensions/string_extensions.dart

const _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'ê': 'e', 'í': 'i', //
  'ó': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ü': 'u', 'ç': 'c',
};

extension StringExtensions on String {
  /// Sem acentos, em minúsculas e com espaços simples, para comparar nomes.
  String get normalized => trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .split('')
      .map((c) => _accents[c] ?? c)
      .join();

  /// Retorna null se a string for vazia, caso contrário retorna ela mesma.
  String? get nullIfEmpty => isEmpty ? null : this;

  /// Capitaliza a primeira letra.
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Capitaliza cada palavra.
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Remove todos os caracteres não numéricos.
  String get onlyNumbers => replaceAll(RegExp(r'[^0-9]'), '');

  /// Verifica se é um e-mail válido.
  bool get isValidEmail {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(this);
  }

  /// Verifica se é uma senha forte (mínimo 8 chars, letras e números).
  bool get isStrongPassword {
    return length >= 8 &&
        contains(RegExp(r'[a-zA-Z]')) &&
        contains(RegExp(r'[0-9]'));
  }

  /// Trunca a string com reticências se ultrapassar [maxLength].
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}…';
  }
}

extension NullableStringExtensions on String? {
  /// Retorna true se a string for null ou vazia.
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Retorna um fallback se a string for null ou vazia.
  String orDefault(String fallback) =>
      isNullOrEmpty ? fallback : this!;
}
