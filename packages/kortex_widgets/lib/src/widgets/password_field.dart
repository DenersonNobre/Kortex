import 'package:flutter/material.dart';

class PasswordField extends StatelessWidget {
  const PasswordField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.enabled = true,
    this.labelText = 'Senha',
    this.hintText,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
    this.obscureText = true,
    this.onToggleVisibility,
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
  final bool obscureText;
  final VoidCallback? onToggleVisibility;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      enabled: enabled,
      obscureText: obscureText,
      autofillHints: const [AutofillHints.password],
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        errorText: errorText,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: onToggleVisibility != null
            ? IconButton(
                onPressed: onToggleVisibility,
                tooltip: obscureText ? 'Mostrar senha' : 'Ocultar senha',
                icon: Icon(
                  obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
    );
  }
}
