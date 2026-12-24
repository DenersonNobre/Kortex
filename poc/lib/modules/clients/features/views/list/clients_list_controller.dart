/// Controller reativo da area de clientes.
///
/// SRP: expor a lista de clientes (com busca por nome), carregar e cadastrar,
/// delegando regra ao `ClientsListUseCases`. NAO faz: UI nem persistencia.
///
/// Patterns: `IKortexController` + `KortexResource` (carga) + sinal de busca.
/// Dependencias: `kortex` + camada `features` do modulo de clientes.
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../../../../../core/result.dart';
import '../../../../../core/ui/error_feedback_mixin.dart';
import '../../../domain/client.dart';
import 'clients_list_usecases.dart';

/// Controller da tela de Clientes.
class ClientsListController extends IKortexController with KortexErrorMixin {
  /// Registra resource e sinais no `disposeBag`.
  ClientsListController(this._useCases) {
    LogManager.scope('Lifecycle').debug('$runtimeType criado');
    clients = autoDispose(
      kortexResource<List<Client>>(() => _load(), immediate: false),
    );
    autoDispose(search);
    autoDispose(form);
  }

  final ClientsListUseCases _useCases;

  /// Campo reativo de nome validado via `kortex_forms`.
  final KortexField<String> nameField = kortexField<String>(
    '',
    validators: [
      kortexValidator<String>().required('Nome obrigatorio').build(),
    ],
  );

  /// Campo reativo de telefone validado via `kortex_lib` (`PhoneBrValidator`).
  final KortexField<String> phoneField = kortexField<String>(
    '',
    validators: [PhoneBrValidator.validate],
  );

  /// Formulario reativo de cadastro de cliente.
  late final KortexForm form = kortexForm([nameField, phoneField]);

  /// Lista de clientes filtrada por [search].
  late final KortexResource<List<Client>> clients;

  /// Termo de busca por nome (`''` = todos).
  final KortexSignal<String> search = KortexSignal('');

  /// Recarrega a lista aplicando a busca ativa.
  Future<void> refresh() => clients.refresh();

  /// Cadastra um cliente; devolve `true` em caso de sucesso.
  Future<bool> createClient(String name, String phone) async {
    final result = await _useCases.createClient(name: name, phone: phone);
    if (result is Failure<Client, AppFailure>) {
      publishError(result.message);
      return false;
    }
    error.value = '';
    await refresh();
    return true;
  }

  /// Limpa a mensagem de erro (apos exibida em `SnackBar`).
  Future<List<Client>> _load() => _useCases.listClients(search: search.peek());
}
