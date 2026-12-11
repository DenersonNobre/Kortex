import 'digits.dart';

/// Parsed fields from a 44-digit NF-e / NFC-e access key.
final class NfeAccessKeyInfo {
  const NfeAccessKeyInfo({
    required this.ufCode,
    required this.yearMonth,
    required this.cnpj,
    required this.model,
    required this.series,
    required this.number,
  });

  /// Two-digit IBGE UF code (positions 0..2).
  final String ufCode;

  /// Issue year and month in `YYMM` format (positions 2..6).
  final String yearMonth;

  /// Issuer CNPJ with 14 digits (positions 6..20).
  final String cnpj;

  /// Fiscal document model, e.g. `'55'` (NF-e) or `'65'` (NFC-e) (positions 20..22).
  final String model;

  /// Document series with 3 digits (positions 22..25).
  final String series;

  /// Document number with 9 digits (positions 25..34).
  final String number;
}

/// NF-e / NFC-e 44-digit access key validator, normalizer, and parser.
abstract final class NfeAccessKey {
  /// Strips all non-digit characters from [value].
  static String normalize(String? value) =>
      value == null ? '' : digitsOnly(value);

  /// Returns `true` if [value] has 44 digits and a valid modulo-11 check digit.
  static bool isValid(String? value) {
    final digits = normalize(value);
    if (digits.length != 44) return false;

    final expectedCheckDigit = _computeCheckDigit(digits.substring(0, 43));
    final actualCheckDigit = digits.codeUnitAt(43) - asciiZero;
    return actualCheckDigit == expectedCheckDigit;
  }

  /// Parses a valid 44-digit NF-e / NFC-e access key, or returns `null` if invalid.
  static NfeAccessKeyInfo? parse(String? value) {
    final digits = normalize(value);
    if (!isValid(digits)) return null;

    return NfeAccessKeyInfo(
      ufCode: digits.substring(0, 2),
      yearMonth: digits.substring(2, 6),
      cnpj: digits.substring(6, 20),
      model: digits.substring(20, 22),
      series: digits.substring(22, 25),
      number: digits.substring(25, 34),
    );
  }

  static int _computeCheckDigit(String first43Digits) {
    var sum = 0;
    var weight = 2;
    for (var i = first43Digits.length - 1; i >= 0; i--) {
      final digit = first43Digits.codeUnitAt(i) - asciiZero;
      sum += digit * weight;
      weight = weight == 9 ? 2 : weight + 1;
    }
    final remainder = sum % 11;
    return (remainder == 0 || remainder == 1) ? 0 : 11 - remainder;
  }
}
