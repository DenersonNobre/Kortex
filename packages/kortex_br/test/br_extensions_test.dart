import 'package:kortex_br/kortex_br.dart';
import 'package:test/test.dart';

void main() {
  group('UfBr', () {
    test('contains all 27 Brazilian federative units', () {
      expect(UfBr.values, hasLength(27));
      expect(UfBr.sp.code, 'SP');
      expect(UfBr.sp.name, 'São Paulo');
      expect(UfBr.sp.ibgeCode, 35);
      expect(UfBr.sp.region, 'Sudeste');
      expect(UfBr.df.region, 'Centro-Oeste');
      expect(UfBr.to.ibgeCode, 17);
    });

    test(
      'tryParse resolves by abbreviation case-insensitively and by IBGE',
      () {
        expect(UfBr.tryParse('sp'), UfBr.sp);
        expect(UfBr.tryParse(' SP '), UfBr.sp);
        expect(UfBr.tryParse('35'), UfBr.sp);
        expect(UfBr.tryParse(' 53 '), UfBr.df);
        expect(UfBr.tryParse('XX'), isNull);
        expect(UfBr.tryParse('99'), isNull);
        expect(UfBr.tryParse(''), isNull);
        expect(UfBr.tryParse(null), isNull);
      },
    );
  });

  group('DateBr', () {
    test('formats DateTime to dd/MM/yyyy and dd/MM/yyyy HH:mm', () {
      final dt = DateTime(2026, 4, 5, 9, 7);
      expect(DateBr.format(dt), '05/04/2026');
      expect(DateBr.formatDateTime(dt), '05/04/2026 09:07');
    });

    test('tryParse validates real calendar dates including leap years', () {
      expect(DateBr.tryParse('29/02/2024'), DateTime(2024, 2, 29));
      expect(DateBr.tryParse('29/02/2025'), isNull);
      expect(DateBr.tryParse('31/02/2026'), isNull);
      expect(DateBr.tryParse('31/04/2026'), isNull);
      expect(DateBr.tryParse('00/01/2026'), isNull);
      expect(DateBr.tryParse('2026-04-05'), isNull);
      expect(DateBr.tryParse(null), isNull);
    });

    test('tryParseDateTime validates date and time', () {
      expect(
        DateBr.tryParseDateTime('05/04/2026 14:30'),
        DateTime(2026, 4, 5, 14, 30),
      );
      expect(DateBr.tryParseDateTime('05/04/2026 24:00'), isNull);
      expect(DateBr.tryParseDateTime('05/04/2026 12:60'), isNull);
      expect(DateBr.tryParseDateTime('31/02/2026 10:00'), isNull);
    });

    test('isValid mirrors tryParse', () {
      expect(DateBr.isValid('15/08/2026'), isTrue);
      expect(DateBr.isValid('31/02/2026'), isFalse);
      expect(DateBr.isValid(null), isFalse);
    });
  });

  group('NfeAccessKey', () {
    // 43-digit prefix:
    // UF=35, AAMM=2604, CNPJ=12345678000195, MOD=55, SERIE=001, NUM=000000123,
    // tpEmis=1, cNF=12345678 -> check digit computed with mod 11 weights 2..9.
    const validKey = '35260412345678000195550010000001231123456786';

    test('normalize strips non-digits', () {
      expect(
        NfeAccessKey.normalize(
          '3526 0412 3456 7800 0195 5500 1000 0001 2311 2345 6786',
        ),
        validKey,
      );
      expect(NfeAccessKey.normalize(null), '');
    });

    test('isValid checks 44 digits and modulo-11 check digit', () {
      expect(NfeAccessKey.isValid(validKey), isTrue);
      expect(
        NfeAccessKey.isValid(
          '3526 0412 3456 7800 0195 5500 1000 0001 2311 2345 6786',
        ),
        isTrue,
      );
      expect(
        NfeAccessKey.isValid('35260412345678000195550010000001231123456781'),
        isFalse,
      );
      expect(NfeAccessKey.isValid('1234'), isFalse);
      expect(NfeAccessKey.isValid(null), isFalse);
    });

    test('parse extracts NF-e / NFC-e fields when valid', () {
      final info = NfeAccessKey.parse(validKey);
      expect(info, isNotNull);
      expect(info!.ufCode, '35');
      expect(info.yearMonth, '2604');
      expect(info.cnpj, '12345678000195');
      expect(info.model, '55');
      expect(info.series, '001');
      expect(info.number, '000000123');
      expect(NfeAccessKey.parse('invalid'), isNull);
    });
  });
}
