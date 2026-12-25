import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';

/// 44-digit NF-e / NFC-e access key input field validated with [NfeAccessKey].
class KortexNfeKeyField extends StatelessWidget {
  /// Creates an NF-e access key input bound to [field].
  const KortexNfeKeyField({
    super.key,
    required this.field,
    this.label = 'Chave NF-e',
  });

  /// Reactive form field.
  final KortexField<String> field;

  /// Input label.
  final String label;

  /// Normalizes [raw] to digits only, capped at 44 characters.
  static String format(String raw) {
    final digits = NfeAccessKey.normalize(raw);
    return digits.length > 44 ? digits.substring(0, 44) : digits;
  }

  /// Validates [value] using [NfeAccessKey.isValid].
  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Chave NF-e obrigatoria';
    return NfeAccessKey.isValid(value) ? null : 'Chave NF-e invalida';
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
