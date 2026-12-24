/// Pagina de visitas da POC (`StatelessWidget`).
///
/// SRP: compor filtro de status, lista e acoes, reagindo ao controller.
/// NAO faz: estado de negocio (papel do controller).
///
/// Patterns: `IKortexPage` + `KortexWatch` + `KortexPageShell`.
/// Dependencias: Flutter + `kortex`.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../edit_visits/visit_edit_dialog.dart';

import 'visits_controller.dart';
import 'widgets/visits_list.dart';
import 'dtos/visit_row.dart';

/// Tela principal do app de visitas.
class VisitsPage extends IKortexPage<VisitsController> {
  /// Cria a pagina de visitas.
  const VisitsPage({super.key});

  @override
  Widget buildPage(context, controller) {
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
        onPressed: () => visitEditDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        // Stretch: os filhos ocupam a largura toda, independentemente do
        // estado do corpo (sem isso a linha de filtros centraliza enquanto
        // carrega e "salta" para a esquerda quando os dados chegam).
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusFilter(
            controller: controller,
          ),
          Expanded(
            child: _PageShell(
              controller: controller,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageShell extends StatelessWidget {
  const _PageShell({required this.controller});

  final VisitsController controller;

  @override
  Widget build(BuildContext context) {
    return KortexPageShell<List<VisitRow>>(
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
      dataBuilder: (context, rows) {
        return VisitsList(
          controller: controller,
        );
      },
    );
  }
}

/// Filtro por status da visita.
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
                    selected: active == option.wire,
                    key: Key('visits-filter-${option.wire}'),
                    // Sem checkmark o chip selecionado mantem a largura,
                    // evitando o reflow que desloca a linha ao filtrar.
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
