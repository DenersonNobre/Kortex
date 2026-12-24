/// Composition root do app de visitas.
///
/// SRP: montar o `KortexScope` ligando stores, fachadas e controllers.
/// NAO faz: regra de negocio nem UI.
///
/// Patterns: Scoped Service Locator (sempre via `BuildContext`).
/// Dependencias: Flutter + `kortex` + camadas `features` dos modulos.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/clients/data/client_store.dart';
import '../modules/clients/features/presentation/list_clients/clients_list_usecases.dart';
import '../modules/session/data/session_provider.dart';
import '../modules/session/session.dart';
import '../modules/visits/data/visit_store.dart';
import '../modules/visits/features/visits_features.dart';
import '../modules/visits/features/list_visits/visits_controller.dart';
import 'app_shell.dart';
import 'themes/app_theme.dart';

/// Monta o app de visitas com o escopo raiz.
///
/// [overrides] substitui providers do mesmo tipo (fakes em testes);
/// [seedDemo] cria o cliente de demonstracao no "banco" em memoria.
Widget createVisitsApp({
  List<KortexProvider<dynamic>> overrides = const [],
  bool seedDemo = true,
  bool seedPreview = false,
}) => KortexScope(
  overrides: overrides,
  providers: [
    KortexProvider<InMemoryClientStore>(
      create: (_) =>
          InMemoryClientStore(seedDemo: seedDemo, seedPreview: seedPreview),
    ),
    KortexProvider<InMemoryVisitStore>(
      create: (_) => InMemoryVisitStore(seedDemo: seedPreview),
    ),
    KortexProvider<ISessionProvider>(
      create: (_) => InMemorySessionProvider.demo(),
    ),
    KortexProvider<IVisitUseCases>(
      create: (scope) => DefaultVisitUseCases(
        visits: scope.read<InMemoryVisitStore>(),
        clients: scope.read<InMemoryClientStore>(),
        session: scope.read<ISessionProvider>(),
      ),
    ),
    KortexProvider<ClientsListUseCases>(
      create: (scope) => ClientsListUseCases(scope.read<InMemoryClientStore>()),
    ),
    KortexProvider<VisitsController>(
      create: (scope) => VisitsController(scope.read<IVisitUseCases>())
        ..loadClients()
        ..refresh(),
    ),
  ],
  child: MaterialApp(theme: AppTheme.light, home: const AppShell()),
);

/// Entrada do app de visitas.
void main() => runApp(createVisitsApp());
