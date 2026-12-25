String appShellTemplate(String appTitle) =>
    r"""
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

import '../../modules/home/features/counter/home_page.dart';
import 'app_module.dart';

/// Application shell with theme toggle.
class AppShell extends IKortexPage<AppController> {
  /// Creates the shell.
  const AppShell({super.key});

  @override
  Widget buildPage(BuildContext context) {
    final isDark = controller.themeMode.value == ThemeMode.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('""" +
    appTitle +
    r"""'),
        actions: [
          IconButton(
            key: const Key('theme-toggle'),
            tooltip: isDark ? 'Tema claro' : 'Tema escuro',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: controller.toggleTheme,
          ),
        ],
      ),
      body: const HomePage(),
    );
  }
}
""";
