/// Composition root for the visits module providers.
library;

import 'package:go_router/go_router.dart'; // ignore: depend_on_referenced_packages
import 'package:kortex_lib/kortex_lib.dart';

import '../clients/data/client_store.dart';
import '../../core/session/session.dart';

import 'data/visit_store.dart';
import 'features/presentation/agenda/agenda_controller.dart';
import 'features/presentation/agenda/agenda_usecases.dart';
import 'features/presentation/edit_visits/visit_edit_controller.dart';
import 'features/presentation/edit_visits/visit_edit_usecases.dart';
import 'features/presentation/list_visits/visits_controller.dart';
import 'features/presentation/list_visits/visits_list_usecases.dart';

/// Builds the provider wiring for the visits module.
class VisitsModule extends IKortexRoutedModule {
  @override
  RepoProviders get repositories => [
    bindRepo<InMemoryVisitStore>(
      (_) => InMemoryVisitStore(seedDemo: true),
    ),
  ];

  @override
  UseCaseProviders get useCases => [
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
  ControllerProviders get controllers => [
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

  @override
  List<RouteBase> get routes => const [];

  /// Providers for the agenda scope.
  static IKortexModule agenda({required AgendaUseCases useCases}) =>
      _VisitsAgendaModule(useCases);
}

class _VisitsAgendaModule extends IKortexModule {
  _VisitsAgendaModule(this._useCases);

  final AgendaUseCases _useCases;

  @override
  ControllerProviders get controllers => [
    bindController<AgendaController>(
      (_) => AgendaController(_useCases)..refresh(),
    ),
  ];
}

/// Backward-compatible alias for previous static context name.
typedef VisitsContext = VisitsModule;
