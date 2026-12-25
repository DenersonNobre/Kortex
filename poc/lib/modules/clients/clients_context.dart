/// Composition root for the clients module providers.
library;

import 'package:kortex_lib/kortex_lib.dart';

import 'data/client_store.dart';
import 'features/.index.dart';

/// Builds the provider wiring for the clients module.
class ClientsModule extends IKortexModule {
  @override
  List<KortexUseCaseProvider> get useCases => [
    bindUseCase<ClientsListUseCases>(
      (scope) => ClientsListUseCases(scope.read<InMemoryClientStore>()),
    ),
  ];

  /// Providers for the clients list scope.
  static IKortexModule list({required ClientsListUseCases useCases}) =>
      _ClientsListModule(useCases);
}

class _ClientsListModule extends IKortexModule {
  _ClientsListModule(this._useCases);

  final ClientsListUseCases _useCases;

  @override
  List<KortexControllerProvider> get controllers => [
    bindController<ClientsListController>(
      (_) => ClientsListController(_useCases)..refresh(),
    ),
  ];
}
