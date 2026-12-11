import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_forms/kortex_forms.dart';
import 'package:kortex_widgets/kortex_widgets.dart';

// Worked example from the official RFB manual, section 1.2.
const _cnpj = '12ABC34501DE35';
const _formattedCnpj = '12.ABC.345/01DE-35';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('KortexCnpjField preserves letters and uses a text keyboard', (
    tester,
  ) async {
    final field = KortexField<String>('');
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexCnpjField(field: field)));

    final input = tester.widget<TextField>(find.byType(TextField));
    expect(input.keyboardType, TextInputType.text);

    await tester.enterText(find.byType(TextFormField), _cnpj);
    await tester.pump();

    expect(field.value, _formattedCnpj);
    expect(field.value, hasLength(18));
  });

  testWidgets('KortexCnpjField keeps DVs numeric in its input formatter', (
    tester,
  ) async {
    final field = KortexField<String>('');
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexCnpjField(field: field)));

    await tester.enterText(find.byType(TextFormField), '12ABC34501DE3A5');
    await tester.pump();

    expect(field.value, _formattedCnpj);
  });

  testWidgets(
    'KortexCpfCnpjField switches to CNPJ as soon as a letter appears',
    (tester) async {
      final field = KortexField<String>('');
      addTearDown(field.dispose);

      await tester.pumpWidget(_wrap(KortexCpfCnpjField(field: field)));

      final input = tester.widget<TextField>(find.byType(TextField));
      expect(input.keyboardType, TextInputType.text);

      await tester.enterText(find.byType(TextFormField), '12ABC');
      await tester.pump();
      expect(field.value, '12.ABC');

      await tester.enterText(find.byType(TextFormField), _cnpj);
      await tester.pump();
      expect(field.value, _formattedCnpj);
    },
  );

  test('KortexCpfCnpjField validates an alphanumeric CNPJ as CNPJ', () {
    expect(KortexCpfCnpjField.validate(_cnpj), isNull);
    expect(KortexCpfCnpjField.validate(_formattedCnpj), isNull);
    expect(KortexCpfCnpjField.validate('12ABC34501DE99'), isNotNull);
  });
}
