/// Composition root for the clients module providers.
library;

import 'package:go_router/go_router.dart'; // ignore: depend_on_referenced_packages
import 'package:kortex_lib/kortex_lib.dart';

import 'data/client_store.dart';
import 'features/presentation/list_clients/clients_list_controller.dart';
import 'features/presentation/list_clients/clients_list_usecases.dart';

/// Builds the provider wiring for the clients module.
class ClientsModule extends IKortexRoutedModule {
  @override
  RepoProviders get repositories => [
    bindRepo<InMemoryClientStore>(
      (_) => InMemoryClientStore(seedDemo: true, seedPreview: true),
    ),
  ];

  @override
  UseCaseProviders get useCases => [
    bindUseCase<ClientsListUseCases>(
      (scope) => ClientsListUseCases(scope.read<InMemoryClientStore>()),
    ),
  ];

  @override
  List<RouteBase> get routes => const [];

  /// Providers for the clients list scope.
  static IKortexModule list({required ClientsListUseCases useCases}) =>
      _ClientsListModule(useCases);
}

class _ClientsListModule extends IKortexModule {
  _ClientsListModule(this._useCases);

  final ClientsListUseCases _useCases;

  @override
  ControllerProviders get controllers => [
    bindController<ClientsListController>(
      (_) => ClientsListController(_useCases)..refresh(),
    ),
  ];
}
