import 'digits.dart';

/// Brazilian CNPJ validator and formatter (pure Dart).
abstract final class CnpjValidator {
  static const _weights1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  static const _weights2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  static final _maskCharacters = RegExp(r'[./-]');
  static final _cnpjPattern = RegExp(r'^[0-9A-Z]{12}[0-9]{2}$');
  static final _repeatedDigits = RegExp(r'^([0-9])\1{13}$');

  /// Returns `null` when [value] is a valid CNPJ, or an error message.
  ///
  /// Accepts the formatted shape (`00.000.000/0000-00`) and the raw 14-char
  /// shape. The first 12 positions may be digits or uppercase ASCII letters
  /// (`A-Z`, alphanumeric CNPJ per RFB/SERPRO); the 2 check digits must be
  /// numeric. Letters are **not** uppercased automatically — pass uppercase.
  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'CNPJ obrigatorio';
    final normalized = value.trim().replaceAll(_maskCharacters, '');
    if (normalized.length != 14) return 'CNPJ deve ter 14 digitos';
    if (!_cnpjPattern.hasMatch(normalized) ||
        _repeatedDigits.hasMatch(normalized)) {
      return 'CNPJ invalido';
    }
    final d1 = _checkDigit(normalized.substring(0, 12), _weights1);
    final d2 = _checkDigit('${normalized.substring(0, 12)}$d1', _weights2);
    if ('$d1$d2' != normalized.substring(12)) return 'CNPJ invalido';
    return null;
  }

  /// Returns `true` when [value] is a valid CNPJ.
  static bool isValid(String? value) => validate(value) == null;

  static int _checkDigit(String slice, List<int> weights) {
    var sum = 0;
    for (var i = 0; i < weights.length; i++) {
      // RFB manual: digits keep their values; A-Z use ASCII minus 48.
      sum += (slice.codeUnitAt(i) - asciiZero) * weights[i];
    }
    final rem = sum % 11;
    return rem < 2 ? 0 : 11 - rem;
  }
}

/// Formats a CNPJ string as `00.000.000/0000-00`.
abstract final class CnpjFormatter {
  /// Formats [input] into `00.000.000/0000-00` (or partial while typing).
  ///
  /// The first twelve positions accept uppercase letters and digits; the two
  /// check-digit positions accept digits only.
  static String format(String input) {
    final c = _normalize(input);
    if (c.length <= 2) return c;
    if (c.length <= 5) return '${c.substring(0, 2)}.${c.substring(2)}';
    if (c.length <= 8) {
      return '${c.substring(0, 2)}.${c.substring(2, 5)}.${c.substring(5)}';
    }
    if (c.length <= 12) {
      return '${c.substring(0, 2)}.${c.substring(2, 5)}.${c.substring(5, 8)}/${c.substring(8)}';
    }
    return '${c.substring(0, 2)}.${c.substring(2, 5)}.${c.substring(5, 8)}/${c.substring(8, 12)}-${c.substring(12)}';
  }

  static String _normalize(String input) {
    final raw = cnpjAlphanumericOnly(input);
    final normalized = StringBuffer();
    for (var i = 0; i < raw.length && normalized.length < 14; i++) {
      if (normalized.length >= 12 && !_isDigit(raw[i])) continue;
      normalized.write(raw[i]);
    }
    return normalized.toString();
  }

  static bool _isDigit(String character) {
    final code = character.codeUnitAt(0);
    return code >= asciiZero && code <= asciiZero + 9;
  }
}
