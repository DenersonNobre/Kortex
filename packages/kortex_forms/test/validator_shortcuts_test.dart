import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_forms/kortex_forms.dart';

void main() {
  group('String validation shortcuts', () {
    test('kortexRequired defaults and custom message', () {
      final rule = kortexRequired();
      expect(rule(''), 'Required field');
      expect(rule('   '), 'Required field');
      expect(rule('ok'), isNull);

      expect(kortexRequired('Obrigatório')(''), 'Obrigatório');
    });

    test('kortexMinLength and kortexMaxLength', () {
      expect(kortexMinLength(3)('ab'), 'Minimum 3 characters');
      expect(kortexMinLength(3)('abc'), isNull);
      expect(kortexMinLength(3, 'Curto')('ab'), 'Curto');

      expect(kortexMaxLength(3)('abcd'), 'Maximum 3 characters');
      expect(kortexMaxLength(3)('abc'), isNull);
      expect(kortexMaxLength(3, 'Longo')('abcd'), 'Longo');
    });

    test('kortexExactLength', () {
      expect(kortexExactLength(4)('abc'), 'Must be 4 characters');
      expect(kortexExactLength(4)('abcd'), isNull);
      expect(
        kortexExactLength(4, 'Tamanho inválido')('abc'),
        'Tamanho inválido',
      );
    });

    test('kortexEmail', () {
      expect(kortexEmail()('abc'), 'Invalid email');
      expect(kortexEmail()('dev@bonusoft.com.br'), isNull);
      expect(kortexEmail('E-mail inválido')('abc'), 'E-mail inválido');
    });

    test('kortexUrl', () {
      expect(kortexUrl()('not-a-url'), 'Invalid URL');
      expect(kortexUrl()('https://bonusoft.com.br'), isNull);
      expect(kortexUrl('URL inválida')('ftp://x'), 'URL inválida');
    });

    test('kortexNumeric and kortexAlphanumeric', () {
      expect(kortexNumeric()('12ab'), 'Must contain only digits');
      expect(kortexNumeric()('123456'), isNull);
      expect(kortexNumeric('Só dígitos')('12ab'), 'Só dígitos');

      expect(kortexAlphanumeric()('abc-123'), 'Must be alphanumeric');
      expect(kortexAlphanumeric()('abc123'), isNull);
      expect(kortexAlphanumeric('Alfanumérico')('abc-123'), 'Alfanumérico');
    });

    test('kortexPattern', () {
      final rule = kortexPattern(RegExp(r'^[A-Z]{2}$'), 'Sigla inválida');
      expect(rule('br'), 'Sigla inválida');
      expect(rule('BR'), isNull);
    });

    test('kortexEquals compares against current value', () {
      var password = 'secret';
      final rule = kortexEquals(() => password);
      expect(rule('other'), 'Values do not match');
      expect(rule('secret'), isNull);

      password = 'changed';
      expect(rule('secret'), 'Values do not match');

      expect(
        kortexEquals(() => password, 'Senhas diferentes')('secret'),
        'Senhas diferentes',
      );
    });
  });

  group('Numeric validation shortcuts', () {
    test('kortexMin infers num type from argument', () {
      final rule = kortexMin(18);
      expect(rule(17), 'Must be at least 18');
      expect(rule(18), isNull);
      expect(kortexMin(18, 'Maior de idade')(17), 'Maior de idade');

      final KortexValidator<int> typed = kortexMin<int>(5);
      expect(typed(4), 'Must be at least 5');
    });

    test('kortexMax', () {
      final rule = kortexMax<double>(10.5);
      expect(rule(11), 'Must be at most 10.5');
      expect(rule(10.5), isNull);
      expect(kortexMax(10, 'Máximo 10')(11), 'Máximo 10');
    });

    test('kortexRange', () {
      final rule = kortexRange(18, 120);
      expect(rule(17), 'Must be between 18 and 120');
      expect(rule(120), isNull);
      expect(kortexRange(1, 5, 'Fora da faixa')(6), 'Fora da faixa');
    });

    test('kortexPositive', () {
      final rule = kortexPositive<int>();
      expect(rule(0), 'Must be greater than zero');
      expect(rule(1), isNull);
      expect(kortexPositive<int>('Positivo')(0), 'Positivo');
    });
  });

  group('Collection validation shortcuts', () {
    test('kortexNotEmpty is assignable to typed list validators', () {
      final KortexValidator<List<String>> rule = kortexNotEmpty();
      expect(rule([]), 'Select at least one item');
      expect(rule(['a']), isNull);

      expect(
        kortexNotEmpty<String, List<String>>('Selecione')([]),
        'Selecione',
      );
    });

    test('kortexMinItems and kortexMaxItems', () {
      final KortexValidator<List<String>> minRule = kortexMinItems(2);
      expect(minRule(['a']), 'Select at least 2 items');
      expect(minRule(['a', 'b']), isNull);

      final KortexValidator<List<String>> maxRule = kortexMaxItems(2);
      expect(maxRule(['a', 'b', 'c']), 'Select at most 2 items');
      expect(maxRule(['a']), isNull);

      expect(
        kortexMinItems<String, List<String>>(2, 'Poucos itens')(['a']),
        'Poucos itens',
      );
      expect(
        kortexMaxItems<String, List<String>>(2, 'Muitos itens')([
          'a',
          'b',
          'c',
        ]),
        'Muitos itens',
      );
    });
  });

  group('Nullable validation shortcuts', () {
    test('kortexNotNull', () {
      final rule = kortexNotNull<DateTime>('Escolha uma data');
      expect(rule(null), 'Escolha uma data');
      expect(rule(DateTime(2026, 12, 24)), isNull);

      final KortexValidator<String?> defaultRule = kortexNotNull();
      expect(defaultRule(null), 'Required field');
      expect(defaultRule('ok'), isNull);
    });
  });

  group('Equivalence with KortexValidatorBuilder', () {
    test('shortcuts match builder defaults and custom messages', () {
      final pairs = <(KortexValidator<String>, KortexValidator<String>)>[
        (kortexRequired(), kortexValidator<String>().required().build()),
        (kortexMinLength(3), kortexValidator<String>().minLength(3).build()),
        (kortexMaxLength(3), kortexValidator<String>().maxLength(3).build()),
        (
          kortexExactLength(3),
          kortexValidator<String>().exactLength(3).build(),
        ),
        (kortexEmail(), kortexValidator<String>().email().build()),
        (kortexUrl(), kortexValidator<String>().url().build()),
        (kortexNumeric(), kortexValidator<String>().numeric().build()),
        (
          kortexAlphanumeric(),
          kortexValidator<String>().alphanumeric().build(),
        ),
        (
          kortexPattern(RegExp(r'^\d+$'), 'pattern'),
          kortexValidator<String>()
              .pattern(RegExp(r'^\d+$'), 'pattern')
              .build(),
        ),
      ];

      const samples = <String>[
        '',
        '  ',
        'abc',
        '123',
        '123456',
        'dev@bonusoft.com.br',
        'https://bonusoft.com.br',
        'a-b',
      ];
      for (final (shortcut, built) in pairs) {
        for (final sample in samples) {
          expect(shortcut(sample), built(sample), reason: 'sample: "$sample"');
        }
      }
    });

    test('numeric and collection shortcuts match builder', () {
      final minShortcut = kortexMin(5);
      final minBuilt = kortexValidator<int>().min(5).build();
      for (final sample in [4, 5, 6]) {
        expect(minShortcut(sample), minBuilt(sample));
      }

      final rangeShortcut = kortexRange(1, 3);
      final rangeBuilt = kortexValidator<int>().range(1, 3).build();
      for (final sample in [0, 1, 3, 4]) {
        expect(rangeShortcut(sample), rangeBuilt(sample));
      }

      final listShortcut = kortexMaxItems<String, List<String>>(1);
      final listBuilt = kortexValidator<List<String>>().maxItems(1).build();
      for (final sample in <List<String>>[
        [],
        ['a'],
        ['a', 'b'],
      ]) {
        expect(listShortcut(sample), listBuilt(sample));
      }
    });

    test('shortcuts compose inside kortexValidator().use()', () {
      final rule = kortexValidator<String>()
          .use(kortexRequired('Campo obrigatório'))
          .use(kortexEmail())
          .build();

      expect(rule(''), 'Campo obrigatório');
      expect(rule('abc'), 'Invalid email');
      expect(rule('dev@bonusoft.com.br'), isNull);
    });
  });
}
