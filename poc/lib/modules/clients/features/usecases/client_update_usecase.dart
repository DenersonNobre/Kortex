/// Caso de uso de edicao de cliente existente.
///
/// SRP: localizar, revalidar e persistir a edicao devolvendo `IResult`.
/// NAO faz: leitura para a UI.
///
/// Patterns: `IUseCase` com guarda de invariante e `IResult`.
/// Dependencias: porta + dominio (puro).
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../../../../core/types/types.dart';
import '../../domain/client.dart';
import '../../domain/client_failures.dart';
import '../../domain/client_repository.dart';

/// Entrada de edicao: campos nulos mantem o valor atual.
typedef ClientUpdateInput = ({
  int id,
  String? name,
  String? phone,
  String? address,
});

/// Edita nome, telefone ou endereco de um cliente existente.
class ClientUpdateUseCase
    implements IUseCase<ClientUpdateInput, AppResult<Client>> {
  /// Cria o caso de uso sobre [clients].
  const ClientUpdateUseCase(this._clients);

  final IClientRepository _clients;

  /// Atualiza os campos informados; campos nulos ficam como estao.
  @override
  call(ClientUpdateInput input) async {
    final current = await _clients.getById(input.id);

    if (current == null) {
      return const Failure(
        AppFailure(
          ClientFailureCodes.notFound,
          'Cliente não encontrado.',
        ),
      );
    }

    final updated = Client.create(
      name: input.name ?? current.name,
      phone: input.phone ?? current.phone,
      address: input.address ?? current.address,
    );

    if (updated is Failure<Client, AppFailure>) {
      return updated;
    }

    final stored = (updated as Success<Client, AppFailure>).value.copyWith(
      id: current.id,
    );

    return Success(await _clients.save(stored));
  }
}
