/// Shell do app: barra de navegacao entre Visitas, Agenda e Clientes.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/clients/clients_context.dart';
import '../modules/clients/features/presentation/list_clients/clients_list_page.dart';
import '../modules/clients/features/presentation/list_clients/clients_list_usecases.dart';
import '../modules/visits/visits_context.dart';
import '../modules/visits/features/presentation/agenda/agenda_page.dart';
import '../modules/visits/features/presentation/agenda/agenda_usecases.dart';
import '../modules/visits/features/presentation/list_visits/visits_page.dart';
import 'app_module.dart';

/// Shell com as tres areas do app.
class AppShell extends IKortexPage<AppController> {
  /// Cria o shell.
  const AppShell({super.key});

  @override
  Widget buildPage(BuildContext context) {
    final isDark = controller.themeMode.value == ThemeMode.dark;
    return KortexNavigationShell(
      destinations: [
        KortexNavDestination(
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment,
          label: 'Visitas',
          page: Stack(
            children: [
              const VisitsPage(),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  key: const Key('theme-toggle'),
                  tooltip: isDark ? 'Tema claro' : 'Tema escuro',
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: controller.toggleTheme,
                ),
              ),
            ],
          ),
        ),
        KortexNavDestination(
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          label: 'Agenda',
          page: Builder(
            builder: (ctx) => KortexModuleScope(
              module: VisitsModule.agenda(
                useCases: ctx.readKortex<AgendaUseCases>(),
              ),
              child: const AgendaPage(),
            ),
          ),
        ),
        KortexNavDestination(
          icon: Icons.business_outlined,
          selectedIcon: Icons.business,
          label: 'Clientes',
          page: Builder(
            builder: (ctx) => KortexModuleScope(
              module: ClientsModule.list(
                useCases: ctx.readKortex<ClientsListUseCases>(),
              ),
              child: const ClientsListPage(),
            ),
          ),
        ),
      ],
    );
  }
}
