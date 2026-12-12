String _formatAppTitle(String appName) {
  final parts = appName
      .split(RegExp(r'[_-]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}');
  return parts.isEmpty ? 'App Kortex Demo' : parts.join(' ');
}

String homeContextTemplate(String appName) {
  final appTitle = _formatAppTitle(appName);
  return '''
import 'package:flutter/widgets.dart';
import 'package:kortex_lib/kortex_lib.dart';

import 'features/counter/home_controller.dart';
import 'features/counter/home_page.dart';

/// Composition root for the `home` module.
abstract final class HomeContext {
  static Widget page({
    String title = '$appTitle',
    void Function(Brightness brightness)? onToggleTheme,
  }) => KortexScope(
    providers: [
      KortexProvider<HomeController>(create: (scope) => HomeController()),
    ],
    child: HomePage(
      title: title,
      onToggleTheme: onToggleTheme,
    ),
  );
}
''';
}
