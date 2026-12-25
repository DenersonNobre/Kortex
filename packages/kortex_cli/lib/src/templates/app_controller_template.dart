String appControllerTemplate() => '''
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

/// Root application controller (global UI state such as [ThemeMode]).
class AppController extends IKortexController {
  AppController() {
    autoDispose(themeMode);
  }

  final themeMode = KortexSignal<ThemeMode>(ThemeMode.system);

  /// Updates the active [ThemeMode].
  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
  }

  /// Toggles between light and dark themes based on [currentBrightness].
  void toggleTheme(Brightness currentBrightness) {
    themeMode.value = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}
''';
