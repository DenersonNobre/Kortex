/// Reactive controller for the clients area.
///
/// SRP: expose the clients list (with name search), load and create clients,
/// delegating rules to `ClientsListUseCases`. Does NOT: own UI or persistence.
///
/// Patterns: `IKortexController` + `KortexResource` (loading) + search signal.
/// Dependencies: `kortex` + clients module feature layer.
library;

import 'package:kortex_lib/kortex_lib.dart';

import 'package:poc/core/core.dart';

import '../../../domain/client.dart';
import 'clients_list_usecases.dart';

/// Controller for the Clients screen.
class ClientsListController extends IKortexController with KortexErrorMixin {
  /// Registers the resource and signals in the `disposeBag`.
  ClientsListController(this._useCases) {
    LogManager.scope('Lifecycle').debug('$runtimeType criado');
    clients = autoDispose(
      kortexResource<List<Client>>(() => _load(), immediate: false),
    );
    autoDispose(search);
    autoDispose(form);
  }

  final ClientsListUseCases _useCases;

  /// Reactive name field validated via `kortex_forms`.
  final nameField = ''.kortexField().required('Nome obrigatório');

  /// Reactive phone field validated via `kortex_lib` (`PhoneBrValidator`).
  final phoneField = ''.kortexField().add(PhoneBrValidator.validate);

  /// Reactive form for client creation.
  late final KortexForm form = kortexForm([nameField, phoneField]);

  /// Clients list filtered by [search].
  late final KortexResource<List<Client>> clients;

  /// Name search term (`''` = all).
  final KortexSignal<String> search = KortexSignal('');

  /// Reloads the list applying the active search.
  Future<void> refresh() => clients.refresh();

  /// Creates a client; returns `true` on success.
  Future<bool> createClient(String name, String phone) async {
    final result = await _useCases.createClient(
      name: name,
      phone: phone,
    );

    if (result is Failure<Client, AppFailure>) {
      publishError(result.message);
      return false;
    }

    error.value = '';

    await refresh();

    return true;
  }

  /// Loads clients using the current search term.
  Future<List<Client>> _load() => _useCases.listClients(
    search: search.peek(),
  );
}
