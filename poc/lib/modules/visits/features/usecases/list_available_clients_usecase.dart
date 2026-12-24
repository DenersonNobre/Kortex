/// Use case for listing available clients for visit scheduling.
///
/// SRP: expose clients for the scheduling form. Does NOT: filter or mutate.
///
/// Patterns: `IUseCase` (simple read).
/// Dependencies: client port (pure).
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../../../clients/domain/client.dart';
import '../../../clients/domain/client_repository.dart';

/// Lists clients available for visit scheduling.
class ListAvailableClientsUseCase implements IUseCase<void, List<Client>> {
  /// Creates the use case over [clients].
  const ListAvailableClientsUseCase(this._clients);

  final IClientRepository _clients;

  @override
  Future<List<Client>> call(void input) => _clients.getAll();
}
