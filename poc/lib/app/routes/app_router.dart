import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../../modules/clients/clients_context.dart';
import '../../modules/clients/data/client_store.dart';
import '../../modules/session/data/session_provider.dart';
import '../../modules/session/domain/session.dart';
import '../../modules/visits/data/visit_store.dart';
import '../../modules/visits/visits_context.dart';
import '../app_shell.dart';
import '../themes/app_theme.dart';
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
        builder: (_, _) => KortexScope(
          providers: [
            KortexProvider<InMemoryClientStore>(
              create: (_) =>
                  InMemoryClientStore(seedDemo: true, seedPreview: true),
            ),
            KortexProvider<InMemoryVisitStore>(
              create: (_) => InMemoryVisitStore(seedDemo: true),
            ),
            KortexProvider<ISessionProvider>(
              create: (_) => InMemorySessionProvider.demo(),
            ),
            ...ClientsModule().providers,
            ...VisitsModule().providers,
          ],
          child: MaterialApp(theme: AppTheme.light, home: const AppShell()),
        ),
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
