String appRouterTemplate() => r'''
import 'package:kortex_state/kortex_state.dart';

import '../app_shell.dart';
import 'app_routes.dart';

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
        ],
      );
}
''';
