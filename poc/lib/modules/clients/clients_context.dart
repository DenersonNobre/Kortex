/// Composition root for the clients module providers.
///
/// SRP: assemble and expose the provider wiring for the clients module.
/// Does NOT: own business rules, UI, or persistence.
///
/// Patterns: static composition root (Scoped Service Locator via BuildContext).
/// Dependencies: `kortex` + clients module layers.
library;

import 'package:kortex_lib/kortex_lib.dart';

import 'data/client_store.dart';
import 'features/presentation/list_clients/clients_list_controller.dart';
import 'features/presentation/list_clients/clients_list_usecases.dart';

/// Builds the provider wiring for the clients module.
abstract final class ClientsContext {
  /// Root-level providers that expose clients module use cases.
  ///
  /// Reads [InMemoryClientStore] from the parent scope.
  static List<KortexProvider<dynamic>> rootProviders() => [
    KortexProvider<ClientsListUseCases>(
      create: (scope) => ClientsListUseCases(scope.read<InMemoryClientStore>()),
    ),
  ];

  /// Providers for the clients list scope.
  ///
  /// Encapsulates [ClientsListController] creation and triggers the initial
  /// refresh, preserving the current loading behavior.
  static List<KortexProvider<dynamic>> listProviders({
    required ClientsListUseCases useCases,
  }) => [
    KortexProvider<ClientsListController>(
      create: (_) => ClientsListController(useCases)..refresh(),
    ),
  ];
}
