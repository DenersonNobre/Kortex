/// Entry point composition for the visits demo app.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/clients/clients_context.dart';
import '../modules/clients/data/client_store.dart';
import '../modules/session/data/session_provider.dart';
import '../modules/session/domain/session.dart';
import '../modules/visits/data/visit_store.dart';
import '../modules/visits/visits_context.dart';
import 'app_shell.dart';
import 'themes/app_theme.dart';

/// Creates the visits demo app with overridable providers.
Widget createVisitsApp({
  List<KortexProvider<dynamic>> overrides = const [],
  bool seedDemo = true,
  bool seedPreview = false,
}) => KortexScope(
  overrides: overrides,
  providers: [
    KortexProvider<InMemoryClientStore>(
      create: (_) => InMemoryClientStore(
        seedDemo: seedDemo,
        seedPreview: seedPreview,
      ),
    ),
    KortexProvider<InMemoryVisitStore>(
      create: (_) => InMemoryVisitStore(seedDemo: seedPreview),
    ),
    KortexProvider<ISessionProvider>(
      create: (_) => InMemorySessionProvider.demo(),
    ),
    ...ClientsModule().providers,
    ...VisitsModule().providers,
  ],
  child: MaterialApp(theme: AppTheme.light, home: const AppShell()),
);
