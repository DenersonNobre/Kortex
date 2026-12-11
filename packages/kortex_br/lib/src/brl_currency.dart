/// Formats and parses Brazilian Real (BRL) values in integer cents.
abstract final class BrlCurrencyFormatter {
  /// Formats [cents] as `R$ 1.234,56` (or `-R$ 1.234,56` when negative).
  static String formatCents(int cents) {
    final isNegative = cents < 0;
    final absCents = cents.abs();
    final reais = (absCents ~/ 100).toString();
    final centavos = (absCents % 100).toString().padLeft(2, '0');
    final buffer = StringBuffer();
    for (var i = 0; i < reais.length; i++) {
      final remaining = reais.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(reais[i]);
    }
    final prefix = isNegative ? '-R\$ ' : 'R\$ ';
    return '$prefix$buffer,$centavos';
  }

  /// Parses a BRL string (e.g. `R$ 1.234,56`) into integer cents, or `null`.
  ///
  /// Values without a decimal comma (e.g. `R$ 5`, `1.234`) are interpreted as
  /// whole reais (`500`, `123400`).
  static int? parseToCents(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final isNegative = input.contains('-');
    final cleaned = input.replaceAll(RegExp(r'[^0-9,]'), '');
    if (cleaned.isEmpty) return null;

    final commaIndex = cleaned.indexOf(',');
    final int cents;
    if (commaIndex == -1) {
      final reais = int.tryParse(cleaned);
      if (reais == null) return null;
      cents = reais * 100;
    } else {
      final reaisPart = cleaned.substring(0, commaIndex);
      final rawCentavos = cleaned.substring(commaIndex + 1).replaceAll(',', '');
      if (reaisPart.isEmpty && rawCentavos.isEmpty) return null;
      final reais = reaisPart.isEmpty ? 0 : int.parse(reaisPart);
      final centavos = int.parse(rawCentavos.padRight(2, '0').substring(0, 2));
      cents = reais * 100 + centavos;
    }
    return isNegative ? -cents : cents;
  }
}
