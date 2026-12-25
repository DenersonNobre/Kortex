/// Pagina de Agenda: grade mensal de cards e detalhe do dia selecionado.
///
/// SRP: compor os cards dos dias do mes e, ao clicar em um dia, virar a
/// pagina para mostrar os compromissos agendados daquele dia.
/// NAO faz: estado de negocio (papel do controller).
///
/// Patterns: `IKortexPage` + `KortexWatch` + `AnimatedSwitcher` + `switch`.
/// Dependencias: Flutter + `kortex`.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import 'widgets/.index.dart';
import 'agenda_controller.dart';

/// Tela de agenda mensal com detalhe diario.
class AgendaPage extends IKortexPage<AgendaController> {
  /// Cria a pagina de agenda.
  const AgendaPage({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return KortexWatch(
      builder: (context, child) {
        final detail = controller.showingDayDetail.value;
        final selected = controller.selectedDay.value;
        return Scaffold(
          appBar: AppBar(
            leading: detail
                ? IconButton(
                    key: const Key('agenda-back'),
                    tooltip: 'Voltar para o mes',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: controller.backToMonth,
                  )
                : null,
            title: Text(
              detail
                  ? 'Agenda — ${DateBr.format(
                      selected,
                    )}'
                  : 'Agenda',
            ),
          ),
          body: AnimatedSwitcher(
            duration: const Duration(
              milliseconds: 280,
            ),
            child: detail
                ? AgendaBody(
                    key: const ValueKey('agenda-detail'),
                    controller: controller,
                  )
                : MonthScheduleGrid(
                    key: const ValueKey('agenda-month'),
                    controller: controller,
                  ),
          ),
        );
      },
    );
  }
}
