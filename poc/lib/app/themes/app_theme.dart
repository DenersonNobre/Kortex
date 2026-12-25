import 'package:flutter/material.dart';

/// Centralized theme for the visits POC app.
abstract final class AppTheme {
  static final ThemeData light = ThemeData(useMaterial3: true);
  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
  );
}
