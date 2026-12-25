/// Porta de persistencia do agregado cliente.
///
/// SRP: contrato minimo de leitura/escrita de clientes.
/// NAO faz: validar regras nem escolher tecnologia.
///
/// Patterns: Port explicita (ISP).
/// Dependencias: apenas a entidade (puro).
library;

import 'package:kortex_lib/kortex_lib.dart';

import 'client.dart';

/// Contrato de persistencia usado pelo modulo de clientes e por `visits`.
abstract interface class IClientRepository implements IKortexRepository {
  /// Lista todos os clientes ordenados por `id`.
  Future<List<Client>> getAll();

  /// Busca por [id] ou `null` quando ausente.
  Future<Client?> getById(int id);

  /// Insere (gera `id` quando `0`) ou substitui pelo `id`.
  Future<Client> save(Client client);
}
