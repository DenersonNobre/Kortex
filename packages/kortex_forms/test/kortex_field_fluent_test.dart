import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_forms/kortex_forms.dart';

void main() {
  group('KortexField.add()', () {
    test('returns the same instance and chains custom validators', () {
      final field = kortexField<String>('');

      final result = field
          .add(kortexRequired())
          .add((value) => value.length < 3 ? 'Too short' : null);

      expect(identical(result, field), isTrue);

      expect(field.isValid, isFalse);
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Required field');

      field.value = 'ab';
      expect(field.isValid, isFalse);
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Too short');

      field.value = 'abc';
      expect(field.isValid, isTrue);
      expect(field.validate(), isTrue);
      expect(field.error.value, isNull);

      field.dispose();
    });

    test('keeps registration order so the first failure wins', () {
      final field = kortexField<String>(
        '',
        validators: [(value) => value.isEmpty ? 'First' : null],
      ).add((value) => value.isEmpty ? 'Second' : null);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'First');

      field.dispose();
    });

    test('does not revalidate immediately when a validator is added', () {
      final field = kortexField<String>('ok');
      expect(field.validate(), isTrue);
      expect(field.error.value, isNull);

      field.add((value) => value == 'ok' ? 'Rejected' : null);

      expect(field.error.value, isNull);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Rejected');

      field.dispose();
    });

    test('honors autoValidate for validators added after construction', () {
      final field = kortexField<String>(
        '',
        autoValidate: true,
      ).add(kortexRequired());

      expect(field.error.value, isNull);

      field.value = '   ';
      expect(field.error.value, 'Required field');

      field.value = 'Ana';
      expect(field.error.value, isNull);

      field.dispose();
    });

    test('preserves reset and dispose semantics after add', () {
      final field = kortexField<String>(
        '',
        autoValidate: true,
      ).add(kortexMinLength(3));

      field.value = 'ab';
      expect(field.error.value, 'Minimum 3 characters');

      field.reset();
      expect(field.value, '');
      expect(field.error.value, isNull);
      expect(field.touched.value, isFalse);
      expect(field.dirty.value, isFalse);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Minimum 3 characters');

      field.dispose();
      expect(() => field.value, throwsStateError);
    });
  });

  group('String field fluent chaining', () {
    test('required applies default and custom messages', () {
      final field = kortexField<String>('').required();

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Required field');

      field.value = '   ';
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Required field');

      field.value = 'Ana';
      expect(field.validate(), isTrue);
      expect(field.error.value, isNull);
      field.dispose();

      final custom = kortexField<String>('').required('Obrigatório');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Obrigatório');
      custom.dispose();
    });

    test('minLength applies default and custom messages', () {
      final field = kortexField<String>('ab').minLength(3);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Minimum 3 characters');

      field.value = 'abc';
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<String>('ab').minLength(3, 'Curto');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Curto');
      custom.dispose();
    });

    test('maxLength applies default and custom messages', () {
      final field = kortexField<String>('abcd').maxLength(3);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Maximum 3 characters');

      field.value = 'abc';
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<String>('abcd').maxLength(3, 'Longo');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Longo');
      custom.dispose();
    });

    test('exactLength applies default and custom messages', () {
      final field = kortexField<String>('abc').exactLength(4);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be 4 characters');

      field.value = 'abcd';
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<String>('abc')
          .exactLength(4, 'Tamanho inválido');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Tamanho inválido');
      custom.dispose();
    });

    test('email applies default and custom messages', () {
      final field = kortexField<String>('abc').email();

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Invalid email');

      field.value = 'dev@bonusoft.com.br';
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<String>('abc').email('E-mail inválido');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'E-mail inválido');
      custom.dispose();
    });

    test('url applies default and custom messages', () {
      final field = kortexField<String>('not-a-url').url();

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Invalid URL');

      field.value = 'https://bonusoft.com.br';
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<String>('ftp://x').url('URL inválida');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'URL inválida');
      custom.dispose();
    });

    test('numeric applies default and custom messages', () {
      final field = kortexField<String>('12ab').numeric();

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must contain only digits');

      field.value = '123456';
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<String>('12ab').numeric('Só dígitos');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Só dígitos');
      custom.dispose();
    });

    test('alphanumeric applies default and custom messages', () {
      final field = kortexField<String>('abc-123').alphanumeric();

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be alphanumeric');

      field.value = 'abc123';
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<String>('abc-123')
          .alphanumeric('Alfanumérico');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Alfanumérico');
      custom.dispose();
    });

    test('pattern applies regex and custom message', () {
      final field = kortexField<String>('br')
          .pattern(RegExp(r'^[A-Z]{2}$'), 'Sigla inválida');

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Sigla inválida');

      field.value = 'BR';
      expect(field.validate(), isTrue);
      field.dispose();
    });

    test('chains required, minLength, and email in order preserving type', () {
      final original = kortexField<String>('');
      final KortexField<String> field = original
          .required()
          .minLength(3)
          .email();

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Required field');

      field.value = 'ab';
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Minimum 3 characters');

      field.value = 'abc';
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Invalid email');

      field.value = 'dev@bonusoft.com.br';
      expect(field.validate(), isTrue);
      expect(field.error.value, isNull);
      field.dispose();
    });
  });

  group('Numeric field fluent chaining', () {
    test('min applies default and custom messages preserving int type', () {
      final original = kortexField<int>(17);
      final KortexField<int> field = original.min(18);

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be at least 18');

      field.value = 18;
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<int>(17).min(18, 'Maior de idade');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Maior de idade');
      custom.dispose();
    });

    test('max applies default and custom messages preserving double type', () {
      final original = kortexField<double>(11.0);
      final KortexField<double> field = original.max(10.5);

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be at most 10.5');

      field.value = 10.5;
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<double>(11.0).max(10.5, 'Máximo 10.5');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Máximo 10.5');
      custom.dispose();
    });

    test('range applies default and custom messages', () {
      final field = kortexField<int>(17).range(18, 120);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be between 18 and 120');

      field.value = 30;
      expect(field.validate(), isTrue);

      field.value = 121;
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be between 18 and 120');
      field.dispose();

      final custom = kortexField<int>(6).range(1, 5, 'Fora da faixa');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Fora da faixa');
      custom.dispose();
    });

    test('positive applies default and custom messages', () {
      final field = kortexField<int>(0).positive();

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be greater than zero');

      field.value = 1;
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<int>(0).positive('Positivo');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Positivo');
      custom.dispose();
    });

    test('chains min, max, and positive preserving int type', () {
      final original = kortexField<int>(0);
      final KortexField<int> field = original.min(1).max(10).positive();

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be at least 1');

      field.value = 11;
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be at most 10');

      field.value = 5;
      expect(field.validate(), isTrue);
      field.dispose();
    });

    test('works on num fields preserving num type', () {
      final original = kortexField<num>(1.5);
      final KortexField<num> field = original.min(2).max(5).positive();

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Must be at least 2');

      field.value = 3.5;
      expect(field.validate(), isTrue);
      field.dispose();
    });
  });

  group('List field fluent chaining', () {
    test('notEmpty applies default and custom messages', () {
      final original = kortexField<List<String>>([]);
      final KortexField<List<String>> field = original.notEmpty();

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Select at least one item');

      field.value = ['a'];
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<List<String>>([]).notEmpty('Selecione');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Selecione');
      custom.dispose();
    });

    test('minItems applies default and custom messages', () {
      final field = kortexField<List<String>>(['a']).minItems(2);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Select at least 2 items');

      field.value = ['a', 'b'];
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<List<String>>(['a'])
          .minItems(2, 'Poucos itens');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Poucos itens');
      custom.dispose();
    });

    test('maxItems applies default and custom messages', () {
      final field = kortexField<List<String>>(['a', 'b', 'c']).maxItems(2);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Select at most 2 items');

      field.value = ['a', 'b'];
      expect(field.validate(), isTrue);
      field.dispose();

      final custom = kortexField<List<String>>(['a', 'b', 'c'])
          .maxItems(2, 'Muitos itens');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Muitos itens');
      custom.dispose();
    });

    test('chains notEmpty, minItems, and maxItems preserving list type', () {
      final original = kortexField<List<String>>([]);
      final KortexField<List<String>> field = original
          .notEmpty()
          .minItems(2)
          .maxItems(2);

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Select at least one item');

      field.value = ['a'];
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Select at least 2 items');

      field.value = ['a', 'b'];
      expect(field.validate(), isTrue);

      field.value = ['a', 'b', 'c'];
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Select at most 2 items');
      field.dispose();
    });

    test('infers element type for non-String lists', () {
      final KortexField<List<int>> field = kortexField<List<int>>([])
          .notEmpty('Informe números')
          .minItems(1);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Informe números');

      field.value = [1];
      expect(field.validate(), isTrue);
      field.dispose();
    });
  });

  group('Generic equals fluent chaining', () {
    test('compares String fields against a lazily evaluated value', () {
      var expected = 'secret';
      final field = kortexField<String>('other').equals(() => expected);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Values do not match');

      field.value = 'secret';
      expect(field.validate(), isTrue);
      expect(field.error.value, isNull);

      expected = 'changed';
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Values do not match');
      field.dispose();

      final custom = kortexField<String>('a')
          .equals(() => 'b', 'Senhas diferentes');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Senhas diferentes');
      custom.dispose();
    });

    test('compares non-String fields preserving the field type', () {
      var expected = 42;
      final original = kortexField<int>(0);
      final KortexField<int> field = original.equals(() => expected);

      expect(identical(field, original), isTrue);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Values do not match');

      field.value = 42;
      expect(field.validate(), isTrue);

      expected = 7;
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Values do not match');
      field.dispose();
    });
  });

  group('Nullable field fluent chaining', () {
    test(
      'notNull fails on null and passes on non-null with default message',
      () {
        final original = kortexField<String?>(null);
        final KortexField<String?> field = original.notNull();

        expect(identical(field, original), isTrue);

        expect(field.validate(), isFalse);
        expect(field.error.value, 'Required field');

        field.value = 'ok';
        expect(field.validate(), isTrue);
        expect(field.error.value, isNull);
        field.dispose();
      },
    );

    test('notNull applies custom message and works on nullable objects', () {
      final custom = kortexField<String?>(null).notNull('Informe o valor');
      expect(custom.validate(), isFalse);
      expect(custom.error.value, 'Informe o valor');
      custom.dispose();

      final KortexField<DateTime?> date = kortexField<DateTime?>(null)
          .notNull('Escolha uma data');
      expect(date.validate(), isFalse);
      expect(date.error.value, 'Escolha uma data');

      date.value = DateTime(2026, 12, 24);
      expect(date.validate(), isTrue);
      date.dispose();
    });

    test('nullable fields still support generic equals after notNull', () {
      final field = kortexField<String?>('secret')
          .notNull()
          .equals(() => 'secret');

      expect(field.validate(), isTrue);

      field.value = 'other';
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Values do not match');
      field.dispose();
    });
  });

  group('Top-level kortexField shortcut chaining', () {
    test(
      'chains String validators from kortexField and honors autoValidate',
      () {
        final field = kortexField<String>(
          '',
          autoValidate: true,
        ).required().minLength(3).email();

        expect(field.error.value, isNull);

        field.value = 'ab';
        expect(field.error.value, 'Minimum 3 characters');

        field.value = 'abc';
        expect(field.error.value, 'Invalid email');

        field.value = 'dev@bonusoft.com.br';
        expect(field.error.value, isNull);
        expect(field.validate(), isTrue);
        field.dispose();
      },
    );

    test('chains numeric and collection validators from kortexField', () {
      final age = kortexField<int>(0).min(18).max(120);
      expect(age.validate(), isFalse);
      expect(age.error.value, 'Must be at least 18');
      age.value = 30;
      expect(age.validate(), isTrue);
      age.dispose();

      final tags = kortexField<List<String>>([]).notEmpty().maxItems(2);
      expect(tags.validate(), isFalse);
      expect(tags.error.value, 'Select at least one item');
      tags.value = ['a', 'b', 'c'];
      expect(tags.validate(), isFalse);
      expect(tags.error.value, 'Select at most 2 items');
      tags.dispose();
    });
  });
}
