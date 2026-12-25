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
import '../../dtos/visit_row.dart';

import 'visits_controller.dart';
import 'widgets/visits_list.dart';

/// Main visits screen.
class VisitsPage extends IKortexPage<VisitsController> {
  /// Creates the visits page.
  const VisitsPage({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visitas técnicas'),
        actions: [
          IconButton(
            tooltip: 'Recarregar',
            key: const Key('visits-refresh'),
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nova visita',
        key: const Key('visits-new'),
        child: const Icon(Icons.add),
        onPressed: () => showVisitEditDialog(context),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusFilter(),
          _PageShell(),
        ],
      ),
    );
  }
}

/// Status filter for visits.
class _StatusFilter extends IKortexWidget<VisitsController> {
  const _StatusFilter();

  @override
  Widget buildPage(BuildContext context) {
    return KortexWatch(
      builder: (context, child) {
        final active = controller.statusFilter.value;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          child: Row(
            children: [
              for (final option in _options)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(option.label),
                    key: Key('visits-filter-${option.wire}'),
                    selected: active == option.wire,
                    // No checkmark keeps selected chip width stable, avoiding
                    // reflow that shifts the row when filtering.
                    showCheckmark: false,
                    onSelected: (_) {
                      controller.applyStatusFilter(option.wire);
                    },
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

class _PageShell extends IKortexWidget<VisitsController> {
  const _PageShell();

  @override
  Widget buildPage(BuildContext context) {
    final editController = context.watchKortex<VisitEditController>();

    return Expanded(
      child: KortexPageShell<List<VisitRow>>(
        useScaffold: false,
        resource: controller.visits,
        error: controller.error,
        isEmpty: (rows) => rows.isEmpty,
        emptyTitle: 'Nenhuma visita encontrada',
        errorBuilder: (context, error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Falha ao carregar as visitas',
              ),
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
    );
  }
}
