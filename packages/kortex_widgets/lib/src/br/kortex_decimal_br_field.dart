import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_forms/kortex_forms.dart';

/// Brazilian decimal input field using comma (`,`) as the decimal separator.
class KortexDecimalBrField extends StatelessWidget {
  /// Creates a BR decimal input bound to [field].
  const KortexDecimalBrField({
    super.key,
    required this.field,
    this.label = 'Valor',
    this.decimalPlaces = 2,
  });

  /// Reactive form field.
  final KortexField<String> field;

  /// Input label.
  final String label;

  /// Maximum decimal digits allowed after the comma.
  final int decimalPlaces;

  /// Formats [raw] keeping digits and at most one comma with [decimalPlaces].
  static String format(String raw, {int decimalPlaces = 2}) {
    final cleaned = raw.replaceAll('.', ',').replaceAll(RegExp(r'[^0-9,]'), '');
    final commaIndex = cleaned.indexOf(',');
    if (commaIndex == -1) return cleaned;
    final intPart = cleaned.substring(0, commaIndex);
    final rawFrac = cleaned.substring(commaIndex + 1).replaceAll(',', '');
    final fracPart = rawFrac.length > decimalPlaces
        ? rawFrac.substring(0, decimalPlaces)
        : rawFrac;
    return '$intPart,$fracPart';
  }

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, _) => TextFormField(
        initialValue: field.value,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          TextInputFormatter.withFunction((_, newValue) {
            final formatted = format(
              newValue.text,
              decimalPlaces: decimalPlaces,
            );
            return TextEditingValue(
              text: formatted,
              selection: TextSelection.collapsed(offset: formatted.length),
            );
          }),
        ],
        decoration: InputDecoration(
          labelText: label,
          errorText: field.touched.value ? field.error.value : null,
        ),
        onChanged: (value) => field.value = value,
      ),
    );
  }
}
