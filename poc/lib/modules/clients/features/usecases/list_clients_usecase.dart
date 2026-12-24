/// Caso de uso de listagem de clientes com filtro por nome.
///
/// SRP: listar clientes e aplicar o filtro de busca. NAO faz: UI nem I/O.
///
/// Patterns: `IUseCase` (query com filtro).
/// Dependencias: porta + dominio (puro).
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../../domain/client.dart';
import '../../domain/client_repository.dart';

/// Entrada da listagem: [search] filtra por nome (sem diferenciar caixa).
typedef ListClientsInput = ({String search});

/// Lista clientes, filtrando por nome quando [input] traz termo nao vazio.
class ListClientsUseCase implements IUseCase<ListClientsInput, List<Client>> {
  /// Cria o caso de uso sobre [clients].
  const ListClientsUseCase(this._clients);

  final IClientRepository _clients;

  @override
  Future<List<Client>> call(ListClientsInput input) async {
    final all = await _clients.listClients();
    final term = input.search.trim().toLowerCase();
    if (term.isEmpty) return all;
    return [
      for (final client in all)
        if (client.name.toLowerCase().contains(term)) client,
    ];
  }
}
