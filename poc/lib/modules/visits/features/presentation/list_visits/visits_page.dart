/// Visits page of the POC (`StatelessWidget`).
///
/// SRP: compose status filter, list and actions, reacting to controllers.
/// Does NOT: own business state (controllers' role).
///
/// Patterns: `IKortexPage` + `KortexWatch` + `KortexPageShell`.
/// Dependencies: Flutter + `kortex`.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../edit_visits/visit_edit_controller.dart';
import '../edit_visits/visit_edit_dialog.dart';
import 'visit_row.dart';
import 'visits_controller.dart';
import 'visits_list.dart';

/// Main visits screen.
class VisitsPage extends IKortexPage<VisitsController> {
  /// Creates the visits page.
  const VisitsPage({super.key});

  @override
  Widget buildPage(BuildContext context, VisitsController controller) {
    final editController = context.readKortex<VisitEditController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visitas técnicas'),
        actions: [
          IconButton(
            key: const Key('visits-refresh'),
            tooltip: 'Recarregar',
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('visits-new'),
        tooltip: 'Nova visita',
        onPressed: () => showVisitEditDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        // Stretch: children take the full width regardless of body state
        // (without this the filter row centers while loading and "jumps" left
        // when data arrives).
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusFilter(controller: controller),
          Expanded(
            child: KortexPageShell<List<VisitRow>>(
              useScaffold: false,
              resource: controller.visits,
              error: controller.error,
              isEmpty: (rows) => rows.isEmpty,
              emptyTitle: 'Nenhuma visita',
              errorBuilder: (context, error, stackTrace) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Falha ao carregar as visitas'),
                    TextButton(
                      key: const Key('visits-retry'),
                      onPressed: controller.refresh,
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              ),
              dataBuilder: (context, rows) => VisitsList(
                listController: controller,
                editController: editController,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Status filter for visits.
class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.controller});

  final VisitsController controller;

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, child) {
        final active = controller.statusFilter.value;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              for (final option in _options)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: Key('visits-filter-${option.wire}'),
                    label: Text(option.label),
                    selected: active == option.wire,
                    // No checkmark keeps selected chip width stable, avoiding
                    // reflow that shifts the row when filtering.
                    showCheckmark: false,
                    onSelected: (_) =>
                        controller.applyStatusFilter(option.wire),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static const _options = [
    (wire: '', label: 'Todas'),
    (wire: 'scheduled', label: 'Agendadas'),
    (wire: 'in_progress', label: 'Em andamento'),
    (wire: 'completed', label: 'Concluídas'),
  ];
}
