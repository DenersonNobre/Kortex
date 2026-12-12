String appControllerTestTemplate(String appName) =>
    '''
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:$appName/app/app_controller.dart';

void main() {
  group('AppController', () {
    test('starts with ThemeMode.system and toggles between light and dark', () {
      final controller = AppController();
      addTearDown(controller.dispose);

      expect(controller.themeMode.value, ThemeMode.system);

      controller.toggleTheme(Brightness.light);
      expect(controller.themeMode.value, ThemeMode.dark);

      controller.toggleTheme(Brightness.dark);
      expect(controller.themeMode.value, ThemeMode.light);

      controller.setThemeMode(ThemeMode.system);
      expect(controller.themeMode.value, ThemeMode.system);
    });
  });
}
''';

String homeControllerTestTemplate(String appName) =>
    '''
import 'package:flutter_test/flutter_test.dart';

import 'package:$appName/modules/home/features/counter/home_controller.dart';

void main() {
  group('HomeController', () {
    test('starts at 0 and increments counter', () {
      final controller = HomeController();
      addTearDown(controller.dispose);

      expect(controller.counter.value, 0);

      controller.increment();
      expect(controller.counter.value, 1);
    });
  });
}
''';
