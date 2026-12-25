/// Composition root for the visits module providers.
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../clients/data/client_store.dart';
import '../session/domain/session.dart';

import 'data/visit_store.dart';
import 'features/.index.dart';

/// Builds the provider wiring for the visits module.
class VisitsModule extends IKortexModule {
  @override
  List<KortexProvider<dynamic>> get useCases => [
    bindUseCase<VisitsListUseCases>(
      (scope) => VisitsListUseCases(
        visits: scope.read<InMemoryVisitStore>(),
        clients: scope.read<InMemoryClientStore>(),
      ),
    ),
    bindUseCase<VisitEditUseCases>(
      (scope) => VisitEditUseCases(
        visits: scope.read<InMemoryVisitStore>(),
        clients: scope.read<InMemoryClientStore>(),
        session: scope.read<ISessionProvider>(),
      ),
    ),
    bindUseCase<AgendaUseCases>(
      (scope) => AgendaUseCases(
        visits: scope.read<InMemoryVisitStore>(),
        clients: scope.read<InMemoryClientStore>(),
      ),
    ),
  ];

  @override
  List<KortexProvider<dynamic>> get controllers => [
    bindController<VisitsController>(
      (scope) => VisitsController(scope.read<VisitsListUseCases>())..refresh(),
    ),
    bindController<VisitEditController>(
      (scope) => VisitEditController(
        scope.read<VisitEditUseCases>(),
        onChanged: scope.read<VisitsController>().refresh,
      )..loadClients(),
    ),
  ];

  /// Providers for the agenda scope.
  static IKortexModule agenda({required AgendaUseCases useCases}) =>
      _VisitsAgendaModule(useCases);

  /// Root-level providers that expose visits module use cases and controllers.
  static List<KortexProvider<dynamic>> rootProviders() =>
      VisitsModule().providers;

  /// Providers for the agenda scope.
  static List<KortexProvider<dynamic>> agendaProviders({
    required AgendaUseCases useCases,
  }) => _VisitsAgendaModule(useCases).providers;
}

class _VisitsAgendaModule extends IKortexModule {
  _VisitsAgendaModule(this._useCases);

  final AgendaUseCases _useCases;

  @override
  List<KortexProvider<dynamic>> get controllers => [
    bindController<AgendaController>(
      (_) => AgendaController(_useCases)..refresh(),
    ),
  ];
}

/// Backward-compatible alias for previous static context name.
typedef VisitsContext = VisitsModule;
