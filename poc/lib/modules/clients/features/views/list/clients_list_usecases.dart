/// Fachada de casos de uso consumida pela tela de lista de clientes.
///
/// SRP: agrupar listagem, criacao e edicao num contrato injetavel na view.
/// NAO faz: regra de negocio (vive nos use cases) nem I/O.
///
/// Patterns: Facade de UseCases (CQRS sem Mediator).
/// Dependencias: use cases + porta (puro).
library;

import '../../../../../core/result.dart';
import '../../../domain/client.dart';
import '../../../domain/client_repository.dart';
import '../../usecases/create_client_usecase.dart';
import '../../usecases/list_clients_usecase.dart';
import '../../usecases/update_client_usecase.dart';

/// Operacoes de clientes consumidas pelo controller da lista.
class ClientsListUseCases {
  /// Monta a fachada sobre o repositorio [clients].
  ClientsListUseCases({required IClientRepository clients})
    : _list = ListClientsUseCase(clients),
      _create = CreateClientUseCase(clients),
      _update = UpdateClientUseCase(clients);

  final ListClientsUseCase _list;
  final CreateClientUseCase _create;
  final UpdateClientUseCase _update;

  /// Lista clientes; [search] filtra por nome (sem diferenciar caixa).
  Future<List<Client>> listClients({String search = ''}) =>
      _list((search: search));

  /// Cria um cliente.
  Future<AppResult<Client>> createClient({
    required String name,
    required String phone,
    String address = '',
  }) => _create((name: name, phone: phone, address: address));

  /// Edita um cliente existente.
  Future<AppResult<Client>> updateClient(
    int id, {
    String? name,
    String? phone,
    String? address,
  }) => _update((id: id, name: name, phone: phone, address: address));
}
