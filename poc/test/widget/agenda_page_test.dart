import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex/kortex.dart';
import 'package:poc/app/app_shell.dart';
import 'package:poc/app/app_module.dart';
import 'package:poc/app/themes/app_theme.dart';
import 'package:poc/modules/clients/clients_context.dart';
import 'package:poc/modules/clients/data/client_store.dart';
import 'package:poc/core/session/session_provider.dart';
import 'package:poc/core/session/session.dart';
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
  group('AgendaPage', () {
    testWidgets('mostra cards do mes e vira para o detalhe do dia vazio', (
      tester,
    ) async {
      await tester.pumpWidget(_app(seedDemo: false));
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('Agenda'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      final today = DateTime.now();
      final todayCard = find.byKey(Key('agenda-day-${today.day}'));
      await tester.scrollUntilVisible(
        todayCard,
        200,
        scrollable: find.descendant(
          of: find.byType(GridView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(todayCard, findsOneWidget);
      await tester.ensureVisible(todayCard);
      await tester.drag(find.byType(GridView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(todayCard);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Nenhuma visita neste dia'), findsOneWidget);

      await tester.tap(find.byKey(const Key('agenda-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('agenda-day-1')), findsOneWidget);
    });

    testWidgets('agenda mostra so a visita do dia agendado', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pump(const Duration(seconds: 2));

      // Agenda uma visita (o controller usa amanha quando nao ha data).
      await tester.tap(find.byKey(const Key('visits-new')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('new-visit-title')),
        'Visita de amanha',
      );
      await tester.tap(find.byKey(const Key('new-visit-save')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agenda'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      // Toca no card de hoje: nao deve ter a visita agendada para amanha.
      final today = DateTime.now();
      final todayCard = find.byKey(Key('agenda-day-${today.day}'));
      await tester.scrollUntilVisible(
        todayCard,
        200,
        scrollable: find.descendant(
          of: find.byType(GridView),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(todayCard);
      await tester.drag(find.byType(GridView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(todayCard);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Visita de amanha'), findsNothing);
      expect(find.text('Nenhuma visita neste dia'), findsOneWidget);

      // Volta para o mes e toca no card de amanha.
      await tester.tap(find.byKey(const Key('agenda-back')));
      await tester.pumpAndSettle();

      final tomorrow = today.add(const Duration(days: 1));
      if (tomorrow.month != today.month) {
        await tester.tap(find.byKey(const Key('agenda-next-month')));
        await tester.pumpAndSettle();
      }
      final tomorrowCard = find.byKey(Key('agenda-day-${tomorrow.day}'));
      await tester.scrollUntilVisible(
        tomorrowCard,
        200,
        scrollable: find.descendant(
          of: find.byType(GridView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.byKey(Key('agenda-day-badge-${tomorrow.day}')),
        findsOneWidget,
      );
      await tester.tap(tomorrowCard);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Visita de amanha'), findsOneWidget);
    });

    testWidgets('navegacao entre areas preserva o estado', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('Clientes'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      // O seed cria o cliente de demonstracao e ele persiste ao voltar.
      expect(find.text('Cliente Demo'), findsOneWidget);

      await tester.tap(find.text('Visitas'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text('Clientes'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Cliente Demo'), findsOneWidget);
    });
  });
}
