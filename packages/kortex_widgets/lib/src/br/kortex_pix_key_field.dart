import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';

/// Brazilian PIX key input field validated with [PixKeyValidator].
class KortexPixKeyField extends StatelessWidget {
  /// Creates a PIX key input bound to [field].
  const KortexPixKeyField({
    super.key,
    required this.field,
    this.label = 'Chave PIX',
  });

  /// Reactive form field.
  final KortexField<String> field;

  /// Input label.
  final String label;

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, _) {
        final error = field.touched.value
            ? (field.error.value ?? PixKeyValidator.validate(field.value))
            : null;
        return TextFormField(
          initialValue: field.value,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(labelText: label, errorText: error),
          onChanged: (value) => field.value = value,
        );
      },
    );
  }
}
