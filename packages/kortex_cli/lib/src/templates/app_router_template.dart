String appRouterTemplate() => '''
import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../../modules/home/home_context.dart';
import '../app_controller.dart';
import 'app_routes.dart';

/// Central Kortex router configuration.
abstract final class AppRouter {
  static final KortexRouter router = KortexRouter(
    routes: [
      KortexRoute(
        path: AppRoutes.initial,
        builder: (context, route) => HomeContext.page(
          onToggleTheme: (Brightness brightness) =>
              context.readKortex<AppController>().toggleTheme(brightness),
        ),
      ),
    ],
  );
}
''';
