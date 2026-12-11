import 'package:flutter/material.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';

import 'kortex_masked_br_field.dart';

/// Brazilian CPF or CNPJ input field that switches mask automatically.
class KortexCpfCnpjField extends StatelessWidget {
  /// Creates a CPF/CNPJ input bound to [field].
  const KortexCpfCnpjField({
    super.key,
    required this.field,
    this.label = 'CPF / CNPJ',
  });

  /// Reactive form field.
  final KortexField<String> field;

  /// Input label.
  final String label;

  /// Formats [raw] as CPF or CNPJ, switching on length or a CNPJ letter.
  static String format(String raw) =>
      _isCnpj(raw) ? CnpjFormatter.format(raw) : CpfFormatter.format(raw);

  /// Validates [value] as CPF or CNPJ, switching on length or a CNPJ letter.
  static String? validate(String? value) => _isCnpj(value ?? '')
      ? CnpjValidator.validate(value)
      : CpfValidator.validate(value);

  static bool _isCnpj(String raw) {
    final characters = cnpjAlphanumericOnly(raw);
    return characters.length > 11 || RegExp(r'[A-Z]').hasMatch(characters);
  }

  @override
  Widget build(BuildContext context) => KortexMaskedBrField(
    field: field,
    label: label,
    format: format,
    keyboardType: TextInputType.text,
  );
}
