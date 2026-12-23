import 'package:flutter/material.dart';
import 'package:kortex_router/kortex_router.dart';

import '../visits_app.dart';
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
        path: AppRoutes.visits,
        name: AppRoutes.visitsName,
        builder: (_, _) => createVisitsApp(seedPreview: true),
      ),
      KortexRoute(
        path: AppRoutes.about,
        name: AppRoutes.aboutName,
        builder: (_, _) =>
            const Scaffold(body: Center(child: Text('Kortex POC'))),
      ),
    ],
  );
}
