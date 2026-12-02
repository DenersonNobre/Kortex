/// Supported credit card brands.
enum KortexCardBrand {
  /// Visa cards.
  visa,

  /// Mastercard cards.
  mastercard,

  /// American Express cards.
  amex,

  /// Elo cards.
  elo,

  /// Hipercard cards.
  hipercard,

  /// Diners Club cards.
  diners,

  /// Discover cards.
  discover,

  /// Unknown or unrecognized card brand.
  unknown,
}

/// Utility for normalizing, detecting, formatting, and validating credit card numbers.
final class KortexCreditCard {
  KortexCreditCard._();

  static final RegExp _nonDigitRegex = RegExp(r'\D');

  /// Removes all non-digit characters from [value].
  static String normalize(String? value) {
    if (value == null || value.isEmpty) {
      return '';
    }
    return value.replaceAll(_nonDigitRegex, '');
  }

  /// Validates [value] using the Luhn algorithm, requiring 13 to 19 digits.
  static bool isValidLuhn(String? value) {
    final digits = normalize(value);
    if (digits.length < 13 || digits.length > 19) {
      return false;
    }

    var sum = 0;
    var doubleDigit = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var digit = digits.codeUnitAt(i) - 48;
      if (doubleDigit) {
        digit *= 2;
        if (digit > 9) {
          digit -= 9;
        }
      }
      sum += digit;
      doubleDigit = !doubleDigit;
    }

    return sum % 10 == 0;
  }

  /// Detects the [KortexCardBrand] from the leading digits of [value].
  static KortexCardBrand detectBrand(String? value) {
    final digits = normalize(value);
    if (digits.isEmpty) {
      return KortexCardBrand.unknown;
    }

    if (_isElo(digits)) {
      return KortexCardBrand.elo;
    }
    if (_isHipercard(digits)) {
      return KortexCardBrand.hipercard;
    }
    if (digits.startsWith('34') || digits.startsWith('37')) {
      return KortexCardBrand.amex;
    }
    if (_isDiners(digits)) {
      return KortexCardBrand.diners;
    }
    if (digits.startsWith('4')) {
      return KortexCardBrand.visa;
    }
    if (_isMastercard(digits)) {
      return KortexCardBrand.mastercard;
    }
    if (_isDiscover(digits)) {
      return KortexCardBrand.discover;
    }

    return KortexCardBrand.unknown;
  }

  /// Formats [value] into digit groups: 4-6-5 for Amex, or 4-digit blocks otherwise.
  static String format(String? value) {
    final digits = normalize(value);
    if (digits.isEmpty) {
      return '';
    }

    if (detectBrand(digits) == KortexCardBrand.amex) {
      return _formatGroups(digits, const [4, 6, 5]);
    }
    return _formatFourDigitBlocks(digits);
  }

  /// Validates [value] and returns [message] if invalid, or `null` if valid.
  static String? validate(
    String? value, {
    String message = 'Invalid credit card number.',
  }) {
    if (!isValidLuhn(value)) {
      return message;
    }
    return null;
  }

  static String _formatGroups(String digits, List<int> groups) {
    final buffer = StringBuffer();
    var index = 0;

    for (final groupSize in groups) {
      if (index >= digits.length) {
        break;
      }
      if (buffer.isNotEmpty) {
        buffer.write(' ');
      }
      final end = (index + groupSize < digits.length)
          ? index + groupSize
          : digits.length;
      buffer.write(digits.substring(index, end));
      index = end;
    }

    if (index < digits.length) {
      buffer.write(' ');
      buffer.write(digits.substring(index));
    }

    return buffer.toString();
  }

  static String _formatFourDigitBlocks(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i += 4) {
      if (i > 0) {
        buffer.write(' ');
      }
      final end = (i + 4 < digits.length) ? i + 4 : digits.length;
      buffer.write(digits.substring(i, end));
    }
    return buffer.toString();
  }

  static bool _isMastercard(String digits) {
    if (digits.length >= 2) {
      final prefix2 = int.tryParse(digits.substring(0, 2));
      if (prefix2 != null && prefix2 >= 51 && prefix2 <= 55) {
        return true;
      }
    }
    if (digits.length >= 4) {
      final prefix4 = int.tryParse(digits.substring(0, 4));
      if (prefix4 != null && prefix4 >= 2221 && prefix4 <= 2720) {
        return true;
      }
    }
    return false;
  }

  static bool _isDiners(String digits) {
    if (digits.startsWith('36') ||
        digits.startsWith('38') ||
        digits.startsWith('39')) {
      return true;
    }
    if (digits.length >= 3) {
      final prefix3 = int.tryParse(digits.substring(0, 3));
      if (prefix3 != null && prefix3 >= 300 && prefix3 <= 305) {
        return true;
      }
    }
    return false;
  }

  static bool _isDiscover(String digits) {
    if (digits.startsWith('6011') || digits.startsWith('65')) {
      return true;
    }
    if (digits.length >= 3) {
      final prefix3 = int.tryParse(digits.substring(0, 3));
      if (prefix3 != null && prefix3 >= 644 && prefix3 <= 649) {
        return true;
      }
    }
    if (digits.length >= 6) {
      final prefix6 = int.tryParse(digits.substring(0, 6));
      if (prefix6 != null && prefix6 >= 622126 && prefix6 <= 622925) {
        return true;
      }
    }
    return false;
  }

  static bool _isHipercard(String digits) {
    const prefixes = [
      '606282',
      '384100',
      '384140',
      '384160',
      '637095',
      '637568',
      '637599',
      '637609',
      '637612',
    ];
    return prefixes.any(digits.startsWith);
  }

  static bool _isElo(String digits) {
    const prefixes = [
      '4011',
      '431274',
      '438935',
      '451416',
      '457393',
      '4576',
      '504175',
      '5090',
      '627780',
      '636297',
      '636368',
    ];
    if (prefixes.any(digits.startsWith)) {
      return true;
    }
    if (digits.length >= 6) {
      final prefix6 = int.tryParse(digits.substring(0, 6));
      if (prefix6 != null &&
          ((prefix6 >= 506699 && prefix6 <= 506778) ||
              (prefix6 >= 650031 && prefix6 <= 650033) ||
              (prefix6 >= 650035 && prefix6 <= 650051) ||
              (prefix6 >= 650405 && prefix6 <= 650439) ||
              (prefix6 >= 650485 && prefix6 <= 650538) ||
              (prefix6 >= 650541 && prefix6 <= 650598) ||
              (prefix6 >= 650700 && prefix6 <= 650718) ||
              (prefix6 >= 650720 && prefix6 <= 650727) ||
              (prefix6 >= 650901 && prefix6 <= 650920) ||
              (prefix6 >= 651652 && prefix6 <= 651679) ||
              (prefix6 >= 655000 && prefix6 <= 655019) ||
              (prefix6 >= 655021 && prefix6 <= 655058))) {
        return true;
      }
    }
    return false;
  }
}
