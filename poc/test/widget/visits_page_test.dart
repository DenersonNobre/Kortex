import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/app/app_shell.dart';
import 'package:poc/app/app_module.dart';
import 'package:poc/app/themes/app_theme.dart';
import 'package:poc/modules/clients/clients_context.dart';
import 'package:poc/modules/clients/data/client_store.dart';
import 'package:poc/modules/session/data/session_provider.dart';
import 'package:poc/modules/session/domain/session.dart';
import 'package:poc/modules/visits/data/visit_store.dart';
import 'package:poc/modules/visits/visits_context.dart';

Widget _app({
  List<KortexProvider<dynamic>> overrides = const [],
  bool seedDemo = true,
  bool seedPreview = false,
}) => KortexScope(
  overrides: [
    KortexProvider<InMemoryClientStore>(
      create: (_) =>
          InMemoryClientStore(seedDemo: seedDemo, seedPreview: seedPreview),
    ),
    KortexProvider<InMemoryVisitStore>(
      create: (_) => InMemoryVisitStore(seedDemo: seedPreview),
    ),
    ...overrides,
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
  group('VisitsPage', () {
    testWidgets('abre com carregamento e depois lista vazia', (tester) async {
      await tester.pumpWidget(_app());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Nenhuma visita encontrada'), findsOneWidget);
    });

    testWidgets('dialog herda o escopo via capture e agenda visita', (
      tester,
    ) async {
      await tester.pumpWidget(_app());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byKey(const Key('visits-new')));
      await tester.pumpAndSettle();

      expect(find.text('Nova visita'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('new-visit-title')),
        'Troca do roteador',
      );
      await tester.ensureVisible(find.byKey(const Key('new-visit-save')));
      await tester.tap(find.byKey(const Key('new-visit-save')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Nova visita'), findsNothing);
      expect(find.text('Troca do roteador'), findsOneWidget);
    });

    testWidgets('inicia e conclui a visita pela lista', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byKey(const Key('visits-new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('new-visit-title')), 'Troca');
      await tester.ensureVisible(find.byKey(const Key('new-visit-save')));
      await tester.tap(find.byKey(const Key('new-visit-save')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('visit-start-1')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.byKey(const Key('visit-complete-1')), findsOneWidget);

      await tester.tap(find.byKey(const Key('visit-complete-1')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('filtro por status esconde visitas de outro status', (
      tester,
    ) async {
      await tester.pumpWidget(_app());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byKey(const Key('visits-new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('new-visit-title')), 'Troca');
      await tester.ensureVisible(find.byKey(const Key('new-visit-save')));
      await tester.tap(find.byKey(const Key('new-visit-save')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('visits-filter-completed')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Troca'), findsNothing);
      expect(find.text('Nenhuma visita encontrada'), findsOneWidget);
    });

    testWidgets('falha de infraestrutura mostra retry e recupera', (
      tester,
    ) async {
      final failing = InMemoryVisitStore(latency: Duration.zero)
        ..failNext = true;
      await tester.pumpWidget(
        _app(
          overrides: [KortexProvider<InMemoryVisitStore>.value(value: failing)],
        ),
      );
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Falha ao carregar as visitas'), findsOneWidget);

      await tester.tap(find.byKey(const Key('visits-retry')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Nenhuma visita encontrada'), findsOneWidget);
    });
  });
}
