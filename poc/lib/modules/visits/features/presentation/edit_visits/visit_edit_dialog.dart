/// Dialog for creating a new visit (captures the overlay scope).
///
/// SRP: collect title and client and delegate scheduling to the edit
/// controller from the captured scope. Does NOT: own business rules or data
/// loading.
///
/// Patterns: captured-scope dialog + local form state.
/// Dependencies: Flutter + `kortex`.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/modules/clients/domain/.index.dart' show Client;

import 'visit_edit_controller.dart';

/// Opens the new-visit dialog inheriting the screen scope.
Future<void> showVisitEditDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => KortexScope.capture(
      child: const VisitEditDialog(),
      context: context,
    ),
  );
}

/// Form dialog for scheduling a new visit.
class VisitEditDialog extends StatelessWidget {
  /// Creates the dialog.
  const VisitEditDialog({super.key});

  @override
  Widget build(BuildContext context) {
    var title = '';
    final controller = context.readKortex<VisitEditController>();

    return KortexScope(
      providers: [
        KortexProvider<KortexSignal<int?>>(
          create: (_) => kortexSignal<int?>(null),
        ),
      ],
      child: Builder(
        builder: (context) {
          final clientIdSignal = context.readKortex<KortexSignal<int?>>();

          return AlertDialog(
            title: const Text('Nova visita'),
            content: KortexWatch(
              builder: (context, child) {
                final clients = controller.clients.value;

                return Column(
                  spacing: 12,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TitleField(
                      onChanged: (value) {
                        controller.titleField.value = value;
                        title = value;
                      },
                    ),
                    _ClientDropdown(
                      clients: clients,
                      selectedId: clientIdSignal.value ?? clients.first.id,
                      onChanged: (value) => clientIdSignal.value = value,
                    ),
                    Text(
                      'Técnico: ${controller.technicianName}',
                      key: const Key('new-visit-technician'),
                    ),
                  ],
                );
              },
            ),
            actions: [
              TextButton(
                key: const Key('new-visit-cancel'),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                key: const Key('new-visit-save'),
                onPressed: () {
                  _save(
                    context,
                    controller,
                    title,
                    clientIdSignal.value,
                  );
                },
                child: const Text('Agendar'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    VisitEditController controller,
    String title,
    int? clientId,
  ) async {
    final created = await controller.scheduleVisit(
      title,
      clientId: clientId,
    );

    if (!created || !context.mounted) return;

    Navigator.of(context).pop();
  }
}

class _TitleField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _TitleField({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('new-visit-title'),
      initialValue: '',
      decoration: const InputDecoration(labelText: 'Título'),
      onChanged: onChanged,
    );
  }
}

class _ClientDropdown extends StatelessWidget {
  final int selectedId;
  final List<Client> clients;
  final ValueChanged<int?> onChanged;

  const _ClientDropdown({
    required this.clients,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (clients.isEmpty) {
      return const Text(
        'Cadastre um cliente antes de agendar.',
      );
    }

    return DropdownButtonFormField<int>(
      key: const Key('new-visit-client'),
      initialValue: selectedId,
      decoration: const InputDecoration(
        labelText: 'Cliente',
      ),
      items: [
        for (final client in clients)
          DropdownMenuItem(
            value: client.id,
            child: Text(client.name),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
