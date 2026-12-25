import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_forms/kortex_forms.dart';

/// Base masked text field bound to a [KortexField<String>].
class KortexMaskedBrField extends StatefulWidget {
  /// Creates a masked input bound to [field].
  const KortexMaskedBrField({
    super.key,
    required this.field,
    required this.label,
    required this.format,
    this.keyboardType = TextInputType.number,
  });

  /// Reactive form field.
  final KortexField<String> field;

  /// Input label.
  final String label;

  /// Formatter applied on every keystroke.
  final String Function(String raw) format;

  /// Keyboard type.
  final TextInputType keyboardType;

  @override
  State<KortexMaskedBrField> createState() => _KortexMaskedBrFieldState();
}

class _KortexMaskedBrFieldState extends State<KortexMaskedBrField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.field.value);
  }

  @override
  void didUpdateWidget(covariant KortexMaskedBrField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.field, widget.field) &&
        _controller.text != widget.field.value) {
      _syncController(widget.field.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncController(String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, _) {
        final current = widget.field.value;
        if (_controller.text != current) {
          _syncController(current);
        }
        return TextFormField(
          controller: _controller,
          keyboardType: widget.keyboardType,
          inputFormatters: [
            TextInputFormatter.withFunction((_, newValue) {
              final formatted = widget.format(newValue.text);
              return TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            }),
          ],
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: widget.field.touched.value
                ? widget.field.error.value
                : null,
          ),
          onChanged: (value) => widget.field.value = value,
        );
      },
    );
  }
}
