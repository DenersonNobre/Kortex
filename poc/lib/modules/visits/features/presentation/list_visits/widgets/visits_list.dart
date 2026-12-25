/// Visit list with status, client, technician and progress.
///
/// SRP: render each row and dispatch visit actions.
/// Does NOT: load data, own state, or apply business rules.
///
/// Patterns: pure `StatelessWidget` (observation lives in the page).
/// Dependencies: Flutter + `kortex`.
library;

import 'package:flutter/material.dart';

import '../../../../domain/value_objects/visit_status.dart';
import '../../edit_visits/visit_edit_controller.dart';
import '../../../dtos/visit_row.dart';
import '../visits_controller.dart';

/// Visit list for the POC.
class VisitsList extends StatelessWidget {
  /// Creates the list bound to [listController] and [editController].
  const VisitsList({
    super.key,
    required this.listController,
    required this.editController,
  });

  /// Controller that owns the list state.
  final VisitsController listController;

  /// Controller that owns visit mutations.
  final VisitEditController editController;

  @override
  Widget build(BuildContext context) {
    final rows = listController.visits.state.value.valueOrNull ?? const [];
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Nenhuma visita encontrada'),
      );
    }
    return ListView.builder(
      itemCount: rows.length,
      itemBuilder: (_, index) =>
          _VisitTile(editController: editController, row: rows[index]),
    );
  }
}

/// A single visit row with status actions.
class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.editController, required this.row});

  final VisitEditController editController;
  final VisitRow row;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: Key('visit-${row.id}'),
      title: Text(row.title),
      subtitle: Text('${row.clientName} · ${row.technicianName}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${(row.progress * 100).round()}%'),
          const SizedBox(width: 8),
          if (row.status == EVisitStatus.scheduled.wire)
            IconButton(
              tooltip: 'Iniciar',
              key: Key('visit-start-${row.id}'),
              icon: const Icon(Icons.play_arrow),
              onPressed: () => editController.startVisit(row.id),
            ),
          if (row.status == EVisitStatus.inProgress.wire)
            IconButton(
              tooltip: 'Concluir',
              key: Key('visit-complete-${row.id}'),
              icon: const Icon(Icons.check),
              onPressed: () => editController.completeVisit(row.id),
            ),
        ],
      ),
    );
  }
}
