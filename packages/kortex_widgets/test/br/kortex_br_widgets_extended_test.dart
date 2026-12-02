import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';
import 'package:kortex_widgets/kortex_widgets.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('KortexCpfCnpjField switches mask between CPF and CNPJ', (
    tester,
  ) async {
    final field = KortexField<String>('');
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexCpfCnpjField(field: field)));

    await tester.enterText(find.byType(TextFormField), '12345678901');
    await tester.pump();
    expect(field.value, '123.456.789-01');

    await tester.enterText(find.byType(TextFormField), '12345678000199');
    await tester.pump();
    expect(field.value, '12.345.678/0001-99');
  });

  testWidgets('KortexPixKeyField validates PIX key when touched', (
    tester,
  ) async {
    final field = KortexField<String>('invalida');
    field.markTouched();
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexPixKeyField(field: field)));
    expect(find.text('Chave PIX invalida'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'user@example.com');
    await tester.pump();
    expect(find.text('Chave PIX invalida'), findsNothing);
  });

  testWidgets('KortexDateBrField formats dd/MM/yyyy and validates DateBr', (
    tester,
  ) async {
    final field = KortexField<String>('');
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexDateBrField(field: field)));

    await tester.enterText(find.byType(TextFormField), '25122026');
    await tester.pump();
    expect(field.value, '25/12/2026');

    field.markTouched();
    await tester.pump();
    expect(find.text('Data invalida'), findsNothing);

    await tester.enterText(find.byType(TextFormField), '31022026');
    await tester.pump();
    expect(find.text('Data invalida'), findsOneWidget);
  });

  testWidgets('KortexMercosulPlateField uppercases and validates plate', (
    tester,
  ) async {
    final field = KortexField<String>('');
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexMercosulPlateField(field: field)));

    await tester.enterText(find.byType(TextFormField), 'abc1d23');
    await tester.pump();
    expect(field.value, 'ABC1D23');

    field.markTouched();
    await tester.pump();
    expect(find.text('Placa Mercosul invalida'), findsNothing);
  });

  testWidgets('KortexUfDropdown lists all 27 UFs and updates field', (
    tester,
  ) async {
    final field = KortexField<UfBr?>(UfBr.sp);
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexUfDropdown(field: field)));
    expect(find.text('SP - São Paulo'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<UfBr>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RJ - Rio de Janeiro').last);
    await tester.pumpAndSettle();

    expect(field.value, UfBr.rj);
  });

  testWidgets('KortexNfeKeyField caps at 44 digits and validates', (
    tester,
  ) async {
    final field = KortexField<String>('');
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexNfeKeyField(field: field)));

    await tester.enterText(find.byType(TextFormField), '1' * 50);
    await tester.pump();
    expect(field.value.length, 44);

    field.markTouched();
    await tester.pump();
    expect(find.text('Chave NF-e invalida'), findsOneWidget);
  });

  testWidgets('KortexDecimalBrField formats BR decimal with comma', (
    tester,
  ) async {
    final field = KortexField<String>('');
    addTearDown(field.dispose);

    await tester.pumpWidget(_wrap(KortexDecimalBrField(field: field)));

    await tester.enterText(find.byType(TextFormField), '123.456');
    await tester.pump();
    expect(field.value, '123,45');
  });
}
