import 'package:flutter/material.dart';

class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.enabled = true,
    this.labelText = 'E-mail',
    this.hintText,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
    this.errorText,
  });

  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final String labelText;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        errorText: errorText,
        prefixIcon: const Icon(Icons.email_outlined),
      ),
    );
  }
}
