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

  /// Formats [raw] as CPF (<= 11 digits) or CNPJ (> 11 digits).
  static String format(String raw) {
    final digits = digitsOnly(raw);
    return digits.length <= 11
        ? CpfFormatter.format(raw)
        : CnpjFormatter.format(raw);
  }

  /// Validates [value] as CPF (<= 11 digits) or CNPJ (> 11 digits).
  static String? validate(String? value) {
    final digits = digitsOnly(value ?? '');
    return digits.length <= 11
        ? CpfValidator.validate(value)
        : CnpjValidator.validate(value);
  }

  @override
  Widget build(BuildContext context) => KortexMaskedBrField(
    field: field,
    label: label,
    format: format,
  );
}
