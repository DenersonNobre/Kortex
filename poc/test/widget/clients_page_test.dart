import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/app/app_shell.dart';
import 'package:poc/app/app_module.dart';
import 'package:poc/app/themes/app_theme.dart';
import 'package:poc/modules/clients/clients_context.dart';
import 'package:poc/modules/clients/data/client_store.dart';
import 'package:poc/modules/clients/features/presentation/list_clients/clients_list_controller.dart';
import 'package:poc/modules/clients/features/presentation/list_clients/clients_list_usecases.dart';
import 'package:poc/modules/session/data/session_provider.dart';
import 'package:poc/modules/session/domain/session.dart';
import 'package:poc/modules/visits/data/visit_store.dart';
import 'package:poc/modules/visits/visits_context.dart';

import '../support/controller_lifecycle.dart';

/// Fachada sobre store em memoria (sem latencia).
ClientsListUseCases _useCases([InMemoryClientStore? store]) =>
    ClientsListUseCases(store ?? InMemoryClientStore(latency: Duration.zero));

Widget _app({bool seedDemo = true}) => KortexScope(
  overrides: [
    KortexProvider<InMemoryClientStore>(
      create: (_) => InMemoryClientStore(seedDemo: seedDemo),
    ),
    KortexProvider<InMemoryVisitStore>(
      create: (_) => InMemoryVisitStore(),
    ),
  ],
  providers: [
    KortexProvider<ISessionProvider>(
      create: (_) => InMemorySessionProvider.demo(),
    ),
    ...ClientsModule().providers,
    ...VisitsModule().providers,
    KortexProvider<AppController>(create: (_) => AppController()),
  ],
  child: MaterialApp(theme: AppTheme.light, home: const AppShell()),
);

void main() {
  group('ClientsListController', () {
    test('carrega a lista e cadastra cliente', () async {
      final controller = track(ClientsListController(_useCases()));

      await controller.refresh();
      expect(controller.clients.state.value.valueOrNull, isEmpty);

      final created = await controller.createClient('Empresa X', '11988887777');

      expect(created, isTrue);
      expect(controller.clients.state.value.valueOrNull, hasLength(1));
      expect(
        controller.clients.state.value.valueOrNull!.single.name,
        'Empresa X',
      );
      controller.dispose();
    });

    test('telefone invalido publica erro e nao cadastra', () async {
      final controller = track(ClientsListController(_useCases()));
      await controller.refresh();

      final created = await controller.createClient('Empresa X', '1');

      expect(created, isFalse);
      expect(controller.error.value, isNotEmpty);
      expect(controller.clients.state.value.valueOrNull, isEmpty);
      controller.dispose();
    });

    test('busca por nome filtra a lista', () async {
      final controller = track(ClientsListController(_useCases()));
      await controller.refresh();
      await controller.createClient('Empresa Alfa', '11988887777');
      await controller.createClient('Beta Ltda', '11977776666');

      controller.search.value = 'alfa';
      await controller.refresh();

      expect(controller.clients.state.value.valueOrNull, hasLength(1));
      expect(
        controller.clients.state.value.valueOrNull!.single.name,
        'Empresa Alfa',
      );
      controller.dispose();
    });
  });

  group('ClientsListPage', () {
    testWidgets('lista vazia mostra estado explicito', (tester) async {
      await tester.pumpWidget(_app(seedDemo: false));
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('Clientes'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Nenhum cliente'), findsOneWidget);
    });

    testWidgets('cadastra cliente pelo dialog', (tester) async {
      await tester.pumpWidget(_app(seedDemo: false));
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('Clientes'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byKey(const Key('clients-new')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('client-name')),
        'Empresa Nova',
      );
      await tester.enterText(
        find.byKey(const Key('client-phone')),
        '11955554444',
      );
      await tester.tap(find.byKey(const Key('client-save')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Empresa Nova'), findsOneWidget);
    });
  });
}
