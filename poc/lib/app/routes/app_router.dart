import 'package:kortex_lib/kortex_lib.dart';

import '../app_shell.dart';
import 'app_routes.dart';

final class _LegacyRedirectGuard implements IKortexGuard {
  const _LegacyRedirectGuard();

  @override
  String? redirect(KortexRouteContext context) =>
      context.matchedLocation == '/home' ? AppRoutes.visits : null;
}

/// Central router configuration for the visits POC app.
abstract final class AppRouter {
  static KortexRouter createRouter() => KortexRouter(
    initialLocation: AppRoutes.initial,
    guards: const [_LegacyRedirectGuard()],
    routes: [
      KortexRoute(
        path: AppRoutes.initial,
        name: AppRoutes.visitsName,
        builder: (context, state) => const AppShell(),
      ),
      KortexRoute(
        path: AppRoutes.about,
        name: AppRoutes.aboutName,
        builder: (context, state) => const AppShell(),
      ),
    ],
  );
}
