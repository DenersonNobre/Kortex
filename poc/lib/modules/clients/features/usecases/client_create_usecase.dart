/// Caso de uso de criacao de cliente.
///
/// SRP: validar e persistir um novo cliente devolvendo `IResult`.
/// NAO faz: leitura para a UI.
///
/// Patterns: `IUseCase` com guarda de invariante e `IResult`.
/// Dependencias: porta + dominio (puro).
library;

import 'package:kortex_lib/kortex_lib.dart';

import 'package:poc/core/core.dart';

import '../../domain/client_repository.dart';
import '../../domain/client.dart';

/// Entrada de criacao de cliente.
typedef ClientCreateInput = ({
  String name,
  String phone,
  String address,
});

/// Cria um cliente validado.
class ClientCreateUseCase
    implements IUseCase<ClientCreateInput, AppResult<Client>> {
  /// Cria o caso de uso sobre [clients].
  const ClientCreateUseCase(this._clients);

  final IClientRepository _clients;

  /// Cria e persiste, ou devolve o `Fail` do VO (nada persiste).
  @override
  call(ClientCreateInput input) async {
    final created = Client.create(
      name: input.name,
      phone: input.phone,
      address: input.address,
    );

    if (created is Failure<Client, AppFailure>) {
      return created;
    }

    return Success(
      await _clients.save(
        (created as Success<Client, AppFailure>).value,
      ),
    );
  }
}
