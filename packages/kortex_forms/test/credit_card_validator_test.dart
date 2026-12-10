import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_forms/kortex_forms.dart';

void main() {
  group('KortexCreditCard.normalize', () {
    test('strips non-digit characters', () {
      expect(
        KortexCreditCard.normalize('4111-1111 1111.1111'),
        '4111111111111111',
      );
    });

    test('returns empty string for null or empty input', () {
      expect(KortexCreditCard.normalize(null), '');
      expect(KortexCreditCard.normalize(''), '');
      expect(KortexCreditCard.normalize('abc-xyz'), '');
    });
  });

  group('KortexCreditCard.isValidLuhn', () {
    test('accepts valid Luhn numbers with 13 to 19 digits', () {
      expect(KortexCreditCard.isValidLuhn('4111111111111111'), isTrue);
      expect(KortexCreditCard.isValidLuhn('4111 1111 1111 1111'), isTrue);
      expect(KortexCreditCard.isValidLuhn('378282246310005'), isTrue);
      expect(KortexCreditCard.isValidLuhn('4000000000006'), isTrue);
      expect(KortexCreditCard.isValidLuhn('4000000000000000006'), isTrue);
    });

    test('rejects invalid Luhn check digits', () {
      expect(KortexCreditCard.isValidLuhn('4111111111111112'), isFalse);
      expect(KortexCreditCard.isValidLuhn('378282246310006'), isFalse);
    });

    test('rejects numbers shorter than 13 or longer than 19 digits', () {
      expect(KortexCreditCard.isValidLuhn('411111111111'), isFalse);
      expect(KortexCreditCard.isValidLuhn('40000000000000000000'), isFalse);
      expect(KortexCreditCard.isValidLuhn(null), isFalse);
      expect(KortexCreditCard.isValidLuhn(''), isFalse);
    });
  });

  group('KortexCreditCard.detectBrand', () {
    test('detects supported card brands', () {
      expect(
        KortexCreditCard.detectBrand('4111111111111111'),
        KortexCardBrand.visa,
      );
      expect(
        KortexCreditCard.detectBrand('5500000000000004'),
        KortexCardBrand.mastercard,
      );
      expect(
        KortexCreditCard.detectBrand('2221000000000009'),
        KortexCardBrand.mastercard,
      );
      expect(
        KortexCreditCard.detectBrand('378282246310005'),
        KortexCardBrand.amex,
      );
      expect(
        KortexCreditCard.detectBrand('340000000000009'),
        KortexCardBrand.amex,
      );
      expect(
        KortexCreditCard.detectBrand('4011780000000000'),
        KortexCardBrand.elo,
      );
      expect(
        KortexCreditCard.detectBrand('6362970000000000'),
        KortexCardBrand.elo,
      );
      expect(
        KortexCreditCard.detectBrand('6062820000000000'),
        KortexCardBrand.hipercard,
      );
      expect(
        KortexCreditCard.detectBrand('30569309025904'),
        KortexCardBrand.diners,
      );
      expect(
        KortexCreditCard.detectBrand('36000000000000'),
        KortexCardBrand.diners,
      );
      expect(
        KortexCreditCard.detectBrand('6011111111111117'),
        KortexCardBrand.discover,
      );
      expect(
        KortexCreditCard.detectBrand('6500000000000000'),
        KortexCardBrand.discover,
      );
    });

    test('returns unknown for unrecognized or empty input', () {
      expect(
        KortexCreditCard.detectBrand('9999999999999999'),
        KortexCardBrand.unknown,
      );
      expect(KortexCreditCard.detectBrand(''), KortexCardBrand.unknown);
      expect(KortexCreditCard.detectBrand(null), KortexCardBrand.unknown);
    });
  });

  group('KortexCreditCard.format', () {
    test('formats standard cards in 4-digit blocks', () {
      expect(
        KortexCreditCard.format('4111111111111111'),
        '4111 1111 1111 1111',
      );
      expect(
        KortexCreditCard.format('5500-0000-0000-0004'),
        '5500 0000 0000 0004',
      );
    });

    test('formats Amex cards in 4-6-5 blocks', () {
      expect(KortexCreditCard.format('378282246310005'), '3782 822463 10005');
    });

    test('returns empty string for null or empty input', () {
      expect(KortexCreditCard.format(null), '');
      expect(KortexCreditCard.format(''), '');
    });
  });

  group('KortexCreditCard.validate', () {
    test('returns null for valid credit card numbers', () {
      expect(KortexCreditCard.validate('4111 1111 1111 1111'), isNull);
      expect(KortexCreditCard.validate('378282246310005'), isNull);
    });

    test('returns default or custom message for invalid numbers', () {
      expect(
        KortexCreditCard.validate('4111111111111112'),
        'Invalid credit card number.',
      );
      expect(
        KortexCreditCard.validate('1234', message: 'Card is invalid'),
        'Card is invalid',
      );
    });
  });
}
