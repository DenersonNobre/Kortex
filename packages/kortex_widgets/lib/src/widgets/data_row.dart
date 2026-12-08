import 'package:flutter/material.dart';

WidgetStateProperty<Color?> dataRowHoverColor(BuildContext context) {
  return WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed)) {
      return Theme.of(context).colorScheme.primary.withValues(alpha: 0.10);
    }
    return null;
  });
}
