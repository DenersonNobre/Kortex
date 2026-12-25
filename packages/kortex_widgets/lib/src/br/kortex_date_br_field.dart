import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';

/// Brazilian date input field (`dd/MM/yyyy`) validated with [DateBr].
class KortexDateBrField extends StatelessWidget {
  /// Creates a `dd/MM/yyyy` input bound to [field].
  const KortexDateBrField({
    super.key,
    required this.field,
    this.label = 'Data',
  });

  /// Reactive form field.
  final KortexField<String> field;

  /// Input label.
  final String label;

  /// Formats raw digits into `dd/MM/yyyy`.
  static String format(String raw) {
    final digits = digitsOnly(raw);
    final capped = digits.length > 8 ? digits.substring(0, 8) : digits;
    if (capped.length <= 2) return capped;
    if (capped.length <= 4) {
      return '${capped.substring(0, 2)}/${capped.substring(2)}';
    }
    return '${capped.substring(0, 2)}/${capped.substring(2, 4)}/${capped.substring(4)}';
  }

  /// Validates [value] using [DateBr.tryParse].
  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Data obrigatoria';
    return DateBr.tryParse(value) == null ? 'Data invalida' : null;
  }

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, _) {
        final error = field.touched.value
            ? (field.error.value ?? validate(field.value))
            : null;
        return TextFormField(
          initialValue: field.value,
          keyboardType: TextInputType.number,
          inputFormatters: [
            TextInputFormatter.withFunction((_, newValue) {
              final formatted = format(newValue.text);
              return TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            }),
          ],
          decoration: InputDecoration(labelText: label, errorText: error),
          onChanged: (value) => field.value = value,
        );
      },
    );
  }
}
