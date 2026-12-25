import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';

/// Brazilian Mercosul vehicle plate input field (`AAA0A00`).
class KortexMercosulPlateField extends StatelessWidget {
  /// Creates a Mercosul plate input bound to [field].
  const KortexMercosulPlateField({
    super.key,
    required this.field,
    this.label = 'Placa',
  });

  /// Reactive form field.
  final KortexField<String> field;

  /// Input label.
  final String label;

  /// Normalizes [raw] to uppercase alphanumeric up to 7 characters.
  static String format(String raw) {
    final cleaned = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return cleaned.length > 7 ? cleaned.substring(0, 7) : cleaned;
  }

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, _) {
        final error = field.touched.value
            ? (field.error.value ??
                  MercosulPlateValidator.validate(field.value))
            : null;
        return TextFormField(
          initialValue: field.value,
          keyboardType: TextInputType.text,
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
