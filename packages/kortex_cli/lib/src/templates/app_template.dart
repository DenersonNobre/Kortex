String appTemplate(String appName) =>
    '''
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

import 'app_controller.dart';
import 'routes/app_router.dart';
import 'themes/app_theme.dart';

/// Root application widget configuring theme and router from [AppController].
class App extends KortexPage<AppController> {
  const App({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return MaterialApp.router(
      title: '$appName',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: controller.themeMode.value,
      routerConfig: AppRouter.router.goRouter,
    );
  }
}
''';
