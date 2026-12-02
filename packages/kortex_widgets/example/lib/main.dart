import 'package:flutter/material.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';
import 'package:kortex_widgets/kortex_widgets.dart';

void main() => runApp(const MaterialApp(home: _ExamplePage()));

class _ExamplePage extends StatefulWidget {
  const _ExamplePage();

  @override
  State<_ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<_ExamplePage> {
  final _cpf = kortexField<String>('', validators: [CpfValidator.validate]);
  final _phone = kortexField<String>(
    '',
    validators: [PhoneBrValidator.validate],
  );
  final _birthDate = kortexField<DateTime?>(null);
  final _cpfCnpj = kortexField<String>('');
  final _pix = kortexField<String>('');
  final _dateBr = kortexField<String>('');
  final _plate = kortexField<String>('');
  final _uf = kortexField<UfBr?>(null);
  final _nfe = kortexField<String>('');
  final _amount = kortexField<String>('');

  @override
  void dispose() {
    _cpf.dispose();
    _phone.dispose();
    _birthDate.dispose();
    _cpfCnpj.dispose();
    _pix.dispose();
    _dateBr.dispose();
    _plate.dispose();
    _uf.dispose();
    _nfe.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('kortex_widgets example')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            KortexCpfField(field: _cpf),
            const SizedBox(height: 12),
            KortexPhoneBrField(field: _phone),
            const SizedBox(height: 12),
            KortexDateField(field: _birthDate, label: 'Data de nascimento'),
            const SizedBox(height: 12),
            KortexCpfCnpjField(field: _cpfCnpj),
            const SizedBox(height: 12),
            KortexPixKeyField(field: _pix),
            const SizedBox(height: 12),
            KortexDateBrField(field: _dateBr, label: 'Data BR'),
            const SizedBox(height: 12),
            KortexMercosulPlateField(field: _plate),
            const SizedBox(height: 12),
            KortexUfDropdown(field: _uf),
            const SizedBox(height: 12),
            KortexNfeKeyField(field: _nfe),
            const SizedBox(height: 12),
            KortexDecimalBrField(field: _amount, label: 'Valor (R\$)'),
          ],
        ),
      ),
    );
  }
}
