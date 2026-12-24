/// Caso de uso de criacao de cliente.
///
/// SRP: validar e persistir um novo cliente devolvendo `IResult`.
/// NAO faz: leitura para a UI.
///
/// Patterns: `IUseCase` com guarda de invariante e `IResult`.
/// Dependencias: porta + dominio (puro).
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../../../../core/result.dart';
import '../../domain/client.dart';
import '../../domain/client_repository.dart';

/// Entrada de criacao de cliente.
typedef CreateClientInput = ({String name, String phone, String address});

/// Cria um cliente validado.
class CreateClientUseCase
    implements IUseCase<CreateClientInput, AppResult<Client>> {
  /// Cria o caso de uso sobre [clients].
  const CreateClientUseCase(this._clients);

  final IClientRepository _clients;

  /// Cria e persiste, ou devolve o `Fail` do VO (nada persiste).
  @override
  Future<AppResult<Client>> call(CreateClientInput input) async {
    final created = Client.create(
      name: input.name,
      phone: input.phone,
      address: input.address,
    );
    if (created is Failure<Client, AppFailure>) {
      return created;
    }
    return Success(
      await _clients.saveClient((created as Success<Client, AppFailure>).value),
    );
  }
}
