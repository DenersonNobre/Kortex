String appRouterTemplate() => '''
import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import 'app_routes.dart';

/// Central Kortex router configuration.
abstract final class AppRouter {
  static final KortexRouter router = KortexRouter(
    routes: [
      KortexRoute(
        path: AppRoutes.initial,
        builder: (context, route) => const Scaffold(
          body: Center(child: Text('Kortex App')),
        ),
      ),
    ],
  );
}
''';
