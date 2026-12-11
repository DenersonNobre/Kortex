import 'package:kortex_br/kortex_br.dart';
import 'package:test/test.dart';

// RFB manual, section 1.2:
// https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/documentos-tecnicos/cnpj/manual-dv-cnpj.pdf
const _manualExample = '12ABC34501DE35';
const _manualExampleFormatted = '12.ABC.345/01DE-35';

// Official RFB reference implementations and fixtures:
// https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/documentos-tecnicos/cnpj/codigos-cnpj.zip
// Sources: src/typescript/test.ts and src/java/TesterValidacao.java.
const _rfbNumericValidFixtures = [
  '00000000000191',
  '90.021.382/0001-22',
  '90.024.778/0001-23',
  '90.025.108/0001-21',
  '90.025.255/0001-00',
  '90.024.420/0001-09',
  '90.024.780/0001-00',
  '90.024.779/0001-78',
  '04.740.714/0001-97',
  '44.108.058/0001-29',
];

const _rfbAlphanumericValidFixtures = [
  '1345C3A5000106',
  'R55231B3000757',
  'ABCDEFGHIJKL80',
];

const _rfbInvalidFixtures = [
  r"'!@#$%&*-_=+^~",
  r'$0123456789ABC',
  '0123456?789ABC',
  '0123456789ABC#',
  '12.ABc.345/01DE-35',
  '0000000000019',
  '000000000001911',
  '0000000000019L',
  '000000000001P1',
  '00000000000192',
  'ABCDEFGHIJKL81',
  '00000000000000',
  '00.000.000/0000-00',
];

void main() {
  group('CNPJ alphanumeric validation', () {
    test('accepts the worked example from the official RFB manual', () {
      expect(CnpjValidator.isValid(_manualExample), isTrue);
      expect(CnpjValidator.isValid(_manualExampleFormatted), isTrue);
    });

    test('keeps official RFB numeric reference fixtures valid', () {
      for (final fixture in _rfbNumericValidFixtures) {
        expect(CnpjValidator.isValid(fixture), isTrue, reason: fixture);
      }
    });

    test('accepts official RFB alphanumeric reference fixtures', () {
      for (final fixture in _rfbAlphanumericValidFixtures) {
        expect(CnpjValidator.isValid(fixture), isTrue, reason: fixture);
      }
    });

    test('rejects official RFB invalid fixtures', () {
      for (final fixture in _rfbInvalidFixtures) {
        expect(CnpjValidator.isValid(fixture), isFalse, reason: fixture);
      }
    });

    test('rejects an incorrect DV in the manual example', () {
      expect(CnpjValidator.isValid('12ABC34501DE34'), isFalse);
      expect(CnpjValidator.isValid('12ABC34501DE99'), isFalse);
    });

    test('keeps rejecting repeated numeric CNPJs', () {
      expect(CnpjValidator.isValid('11111111111111'), isFalse);
      expect(CnpjValidator.isValid('11.111.111/1111-11'), isFalse);
    });
  });

  group('CNPJ alphanumeric formatting', () {
    test('preserves letters and applies the official mask', () {
      expect(CnpjFormatter.format(_manualExample), _manualExampleFormatted);
      expect(
        CnpjFormatter.format(_manualExampleFormatted),
        _manualExampleFormatted,
      );
    });

    test('formats partial alphanumeric input without dropping letters', () {
      expect(CnpjFormatter.format('1'), '1');
      expect(CnpjFormatter.format('12A'), '12.A');
      expect(CnpjFormatter.format('12ABC'), '12.ABC');
      expect(CnpjFormatter.format('12ABC345'), '12.ABC.345');
      expect(CnpjFormatter.format('12ABC34501DE'), '12.ABC.345/01DE');
    });

    test('normalizes lowercase letters to the official uppercase alphabet', () {
      expect(CnpjFormatter.format('12abc34501de35'), _manualExampleFormatted);
    });

    test('accepts only numeric characters in the two DV positions', () {
      expect(CnpjFormatter.format('12ABC34501DE3A'), '12.ABC.345/01DE-3');
      expect(CnpjFormatter.format('12ABC34501DE3A5'), _manualExampleFormatted);
    });

    test('clips input after fourteen valid positions', () {
      expect(
        CnpjFormatter.format('${_manualExample}999'),
        _manualExampleFormatted,
      );
    });
  });

  group('PIX with CNPJ keys', () {
    test('accepts the official alphanumeric CNPJ as a PIX key', () {
      expect(PixKeyValidator.isValid(_manualExample), isTrue);
      expect(PixKeyValidator.isValid(_manualExampleFormatted), isTrue);
    });

    test('rejects an alphanumeric CNPJ with an invalid DV as a PIX key', () {
      expect(PixKeyValidator.isValid('12ABC34501DE99'), isFalse);
    });
  });
}
