/// Fachada de casos de uso consumida pela tela de lista de clientes.
///
/// SRP: agrupar listagem, criacao e edicao num contrato injetavel na view.
/// NAO faz: regra de negocio (vive nos use cases) nem I/O.
///
/// Patterns: Facade de UseCases (CQRS sem Mediator).
/// Dependencias: use cases + porta (puro).
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../../domain/client.dart';
import '../../../domain/client_repository.dart';
import '../../usecases/client_create_usecase.dart';
import '../../usecases/client_update_usecase.dart';
import '../../usecases/clients_read_usecase.dart';

/// Operacoes de clientes consumidas pelo controller da lista.
class ClientsListUseCases implements IKortexUseCases {
  /// Monta a fachada sobre o repositorio [_clients].
  final IClientRepository _clients;
  ClientsListUseCases(this._clients);

  late final ClientsListUseCase _list = ClientsListUseCase(_clients);
  late final ClientCreateUseCase _create = ClientCreateUseCase(_clients);
  late final ClientUpdateUseCase _update = ClientUpdateUseCase(_clients);

  /// Lista clientes; [search] filtra por nome (sem diferenciar caixa).
  Future<List<Client>> listClients({String search = ''}) =>
      _list((search: search));

  /// Cria um cliente.
  Future<AppResult<Client>> createClient({
    required String name,
    required String phone,
    String address = '',
  }) => _create((
    name: name,
    phone: phone,
    address: address,
  ));

  /// Edita um cliente existente.
  Future<AppResult<Client>> updateClient(
    int id, {
    String? name,
    String? phone,
    String? address,
  }) => _update((
    id: id,
    name: name,
    phone: phone,
    address: address,
  ));
}
