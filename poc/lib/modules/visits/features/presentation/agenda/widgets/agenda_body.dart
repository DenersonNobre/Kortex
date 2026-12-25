import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../../../dtos/visit_row.dart';

import '../agenda_controller.dart';

class AgendaBody extends StatelessWidget {
  final AgendaController controller;
  const AgendaBody({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, child) {
        return switch (controller.agenda.state.value) {
          KortexAsyncLoading<List<VisitRow>>() => const Center(
            child: CircularProgressIndicator(),
          ),

          KortexAsyncError<List<VisitRow>>() => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Falha ao carregar a agenda'),
                TextButton(
                  key: const Key('agenda-retry'),
                  onPressed: controller.refresh,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),

          KortexAsyncData<List<VisitRow>>(value: final rows) =>
            rows.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhuma visita neste dia',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(
                      height: 8,
                    ),
                    itemBuilder: (_, index) {
                      final row = rows[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.event),
                          title: Text(row.title),
                          subtitle: Text(row.clientName),
                        ),
                      );
                    },
                  ),
        };
      },
    );
  }
}
