/// Composition root for the visits module providers.
///
/// SRP: assemble and expose the provider wiring for the visits module.
/// Does NOT: own business rules, UI, or persistence.
///
/// Patterns: static composition root (Scoped Service Locator via BuildContext).
/// Dependencies: `kortex` + visits module layers.
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../clients/data/client_store.dart';
import '../session/session.dart';

import 'data/visit_store.dart';
import 'features/presentation/agenda/agenda_controller.dart';
import 'features/presentation/agenda/agenda_usecases.dart';
import 'features/presentation/edit_visits/visit_edit_controller.dart';
import 'features/presentation/edit_visits/visit_edit_usecases.dart';
import 'features/presentation/list_visits/visits_controller.dart';
import 'features/presentation/list_visits/visits_list_usecases.dart';

/// Builds the provider wiring for the visits module.
abstract final class VisitsContext {
  /// Root-level providers that expose visits module use cases and controllers.
  ///
  /// Reads [InMemoryVisitStore], [InMemoryClientStore] and [ISessionProvider]
  /// from the parent scope.
  static List<KortexProvider<dynamic>> rootProviders() => [
    KortexProvider<VisitsListUseCases>(
      create: (scope) => VisitsListUseCases(
        visits: scope.read<InMemoryVisitStore>(),
        clients: scope.read<InMemoryClientStore>(),
      ),
    ),
    KortexProvider<VisitEditUseCases>(
      create: (scope) => VisitEditUseCases(
        visits: scope.read<InMemoryVisitStore>(),
        clients: scope.read<InMemoryClientStore>(),
        session: scope.read<ISessionProvider>(),
      ),
    ),
    KortexProvider<AgendaUseCases>(
      create: (scope) => AgendaUseCases(
        visits: scope.read<InMemoryVisitStore>(),
        clients: scope.read<InMemoryClientStore>(),
      ),
    ),
    KortexProvider<VisitsController>(
      create: (scope) =>
          VisitsController(scope.read<VisitsListUseCases>())..refresh(),
    ),
    KortexProvider<VisitEditController>(
      create: (scope) => VisitEditController(
        scope.read<VisitEditUseCases>(),
        onChanged: scope.read<VisitsController>().refresh,
      )..loadClients(),
    ),
  ];

  /// Providers for the agenda scope.
  ///
  /// Encapsulates [AgendaController] creation and triggers the initial
  /// refresh, preserving the current loading behavior.
  static List<KortexProvider<dynamic>> agendaProviders({
    required AgendaUseCases useCases,
  }) => [
    KortexProvider<AgendaController>(
      create: (_) => AgendaController(useCases)..refresh(),
    ),
  ];
}
