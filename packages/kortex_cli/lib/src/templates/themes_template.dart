String appColorsTemplate() => '''
import 'package:flutter/material.dart';

/// Base color tokens for the application theme.
abstract final class AppColors {
  static const Color seed = Colors.deepPurple;
}
''';

String lightThemeTemplate() => '''
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds the default Material 3 light theme.
ThemeData buildLightTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.seed,
    brightness: Brightness.light,
  ),
);
''';

String darkThemeTemplate() => '''
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds the default Material 3 dark theme.
ThemeData buildDarkTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.seed,
    brightness: Brightness.dark,
  ),
);
''';

String appThemeTemplate() => '''
import 'package:flutter/material.dart';

import 'dark_theme.dart';
import 'light_theme.dart';

/// Centralized light and dark themes for the application.
abstract final class AppTheme {
  static final ThemeData light = buildLightTheme();
  static final ThemeData dark = buildDarkTheme();
}
''';
