import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_forms/kortex_forms.dart';

void main() {
  group('KortexFieldExtension.kortexField()', () {
    test('creates a field using the receiver as initial value', () {
      final name = 'Ana'.kortexField();

      expect(name.value, 'Ana');
      expect(name.isValid, isTrue);
      expect(name.touched.value, isFalse);
      expect(name.dirty.value, isFalse);

      name.dispose();
    });

    test('injects required validator for String fields before user rules', () {
      final field = ''.kortexField(
        required: 'Name required',
        validators: [(value) => value.isEmpty ? 'User rule ran first' : null],
      );

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Name required');

      field.value = 'Ana';
      expect(field.validate(), isTrue);
      expect(field.error.value, isNull);

      field.dispose();
    });

    test('uses default message from builder when required is empty-safe', () {
      final field = '   '.kortexField(required: 'Required field');

      expect(field.isValid, isFalse);
      expect(field.validate(), isFalse);
      expect(field.error.value, 'Required field');

      field.value = 'ok';
      expect(field.validate(), isTrue);

      field.dispose();
    });

    test('ignores required for non-String fields', () {
      final age = 25.kortexField(required: 'Ignored');

      expect(age.isValid, isTrue);
      expect(age.validate(), isTrue);
      expect(age.error.value, isNull);

      age.dispose();
    });

    test('without required does not inject a validator', () {
      final field = ''.kortexField();

      expect(field.isValid, isTrue);
      expect(field.validate(), isTrue);

      field.dispose();
    });

    test(
      'autoValidate true revalidates on every value change without touched',
      () {
        final field = ''.kortexField(
          required: 'Required field',
          autoValidate: true,
        );

        expect(field.touched.value, isFalse);
        expect(field.error.value, isNull);

        field.value = '   ';
        expect(field.touched.value, isFalse);
        expect(field.error.value, 'Required field');

        field.value = 'Ana';
        expect(field.error.value, isNull);

        field.dispose();
      },
    );

    test('autoValidate false preserves touched-gated validation', () {
      final field = ''.kortexField(required: 'Required field');

      field.value = '   ';
      expect(field.touched.value, isFalse);
      expect(field.error.value, isNull);

      expect(field.validate(), isFalse);
      expect(field.error.value, 'Required field');

      field.value = 'Ana';
      expect(field.error.value, isNull);

      field.dispose();
    });

    test('autoValidate is honored by the top-level kortexField shortcut', () {
      final field = kortexField<String>(
        '',
        validators: [kortexRequired()],
        autoValidate: true,
      );

      field.value = ' ';
      expect(field.error.value, 'Required field');

      field.dispose();
    });

    test('interacts with validators built by kortexValidator', () {
      final password = 'secret'.kortexField(
        validators: [
          kortexValidator<String>().minLength(6, 'Too short').build(),
        ],
      );
      expect(password.validate(), isTrue);

      password.value = '123';
      expect(password.validate(), isFalse);
      expect(password.error.value, 'Too short');

      password.dispose();
    });

    test('supports reset and throws after dispose', () {
      final field = ' '.kortexField(
        required: 'Required field',
        autoValidate: true,
      );
      field.value = '   ';
      expect(field.error.value, 'Required field');

      field.reset();
      expect(field.value, ' ');
      expect(field.error.value, isNull);
      expect(field.touched.value, isFalse);
      expect(field.dirty.value, isFalse);

      field.dispose();
      expect(() => field.value, throwsStateError);
    });

    test('coexists with the top-level kortexField shortcut', () {
      final topLevel = kortexField<int>(3, validators: [kortexMin(1)]);
      final extension = 3.kortexField(validators: [kortexMin(1)]);

      expect(topLevel.validate(), isTrue);
      expect(extension.validate(), isTrue);

      topLevel.dispose();
      extension.dispose();
    });
  });
}
