/// Shell do app: barra de navegacao entre Visitas, Agenda e Clientes.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/modules.dart';
import '../modules/clients/features/presentation/list_clients/clients_list_page.dart';
import '../modules/clients/features/presentation/list_clients/clients_list_usecases.dart';
import '../modules/visits/features/presentation/agenda/agenda_page.dart';
import '../modules/visits/features/presentation/agenda/agenda_usecases.dart';
import '../modules/visits/features/presentation/list_visits/visits_page.dart';

typedef _ShellTab = ({
  IconData icon,
  IconData selectedIcon,
  String label,
  Widget page,
});

/// Shell com as tres areas do app.
class AppShell extends StatelessWidget {
  /// Cria o shell.
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tabs = <_ShellTab>[
      (
        label: 'Visitas',
        icon: Icons.assignment_outlined,
        selectedIcon: Icons.assignment,
        page: const VisitsPage(),
      ),
      (
        label: 'Agenda',
        icon: Icons.calendar_month_outlined,
        selectedIcon: Icons.calendar_month,
        page: Builder(
          builder: (ctx) => KortexScope(
            providers: VisitsContext.agendaProviders(
              useCases: ctx.readKortex<AgendaUseCases>(),
            ),
            child: const AgendaPage(),
          ),
        ),
      ),
      (
        label: 'Clientes',
        icon: Icons.business_outlined,
        selectedIcon: Icons.business,
        page: Builder(
          builder: (ctx) => KortexScope(
            providers: ClientsContext.listProviders(
              useCases: ctx.readKortex<ClientsListUseCases>(),
            ),
            child: const ClientsListPage(),
          ),
        ),
      ),
    ];

    return KortexScope(
      providers: [
        KortexProvider<KortexSignal<int>>(
          create: (_) => kortexSignal<int>(0),
        ),
      ],
      child: Builder(
        builder: (context) {
          final indexSignal = context.readKortex<KortexSignal<int>>();

          return KortexWatch(
            builder: (context, _) {
              final index = indexSignal.value;

              return Scaffold(
                body: IndexedStack(
                  index: index,
                  children: [for (final tab in tabs) tab.page],
                ),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (value) => indexSignal.value = value,
                  destinations: [
                    for (final tab in tabs)
                      NavigationDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: tab.label,
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
