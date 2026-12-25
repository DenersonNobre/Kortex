String appRouterTemplate() => r'''
import 'package:kortex_lib/kortex_lib.dart';

import '../../modules/home/home_context.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Central Kortex router configuration.
abstract final class AppRouter {
  static KortexRouter createRouter() => KortexRouter(
        initialLocation: AppRoutes.initial,
        routes: [
          KortexRoute(
            path: AppRoutes.initial,
            name: 'home',
            builder: (context, state) => const AppShell(),
          ),
          moduleRoute(HomeModule()),
        ],
      );
}
''';
