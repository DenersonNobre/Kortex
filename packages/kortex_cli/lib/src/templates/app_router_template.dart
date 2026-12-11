String appRouterTemplate() => '''
import 'package:kortex_lib/kortex_lib.dart';

import '../home/home_page.dart';
import 'app_routes.dart';

/// Central Kortex router configuration.
abstract final class AppRouter {
  static final KortexRouter router = KortexRouter(
    routes: [
      KortexRoute(
        path: AppRoutes.initial,
        builder: (context, route) =>
            const HomePage(title: 'Flutter Demo Home Page'),
      ),
    ],
  );
}
''';
