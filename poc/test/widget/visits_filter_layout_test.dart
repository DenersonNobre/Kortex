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
  group('filtro de status (estabilidade visual)', () {
    testWidgets('chip nao se desloca ao filtrar (sem reflow)', (tester) async {
      await tester.pumpWidget(_app());
      await tester.pump(const Duration(seconds: 3));

      final chip = find.byKey(const Key('visits-filter-scheduled'));
      final initial = tester.getRect(chip);

      await tester.tap(chip);

      // A troca de filtro passa pelo estado de carregamento: a posicao
      // precisa permanecer identica em todos os frames.
      for (final ms in [16, 100, 200, 400]) {
        await tester.pump(Duration(milliseconds: ms));
        expect(tester.getRect(chip), initial, reason: 'chip deslocou em T+$ms');
      }
    });
  });
}
