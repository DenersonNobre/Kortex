/// Clients page of the POC (`StatelessWidget`).
///
/// SRP: list/search clients and open the creation dialog.
/// Does NOT: own business state (controller's role).
///
/// Patterns: `IKortexPage` + `KortexPageShell` (resource state + search +
/// SnackBar error).
/// Dependencies: Flutter + `kortex`.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../../../domain/client.dart';
import '../edit_client/client_edit_dialog.dart';
import 'clients_list_controller.dart';

/// Clients screen (served site).
class ClientsListPage extends IKortexPage<ClientsListController> {
  /// Creates the clients page.
  const ClientsListPage({super.key});

  @override
  Widget buildPage(
    BuildContext context,
    ClientsListController controller,
  ) {
    return KortexPageShell<List<Client>>(
      resource: controller.clients,
      error: controller.error,
      useScaffold: true,
      title: 'Clientes',
      searchHint: 'Buscar por nome',
      onSearchChanged: (value) {
        controller.search.value = value;
        controller.refresh();
      },
      isEmpty: (clients) => clients.isEmpty,
      emptyTitle: 'Nenhum cliente',
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Falha ao carregar os clientes'),
              TextButton(
                key: const Key('clients-retry'),
                onPressed: controller.refresh,
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        );
      },
      dataBuilder: (context, clients) {
        return ListView.builder(
          itemCount: clients.length,
          itemBuilder: (context, index) {
            final client = clients[index];
            return ListTile(
              key: Key('client-${client.id}'),
              leading: const Icon(Icons.business),
              title: Text(client.name),
              subtitle: Text(client.phone),
            );
          },
        );
      },
      floatingActionButton: FloatingActionButton(
        key: const Key('clients-new'),
        tooltip: 'Novo cliente',
        onPressed: () => showNewClientDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
