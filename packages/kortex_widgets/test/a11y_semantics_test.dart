import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_widgets/kortex_widgets.dart';

void main() {
  testWidgets('BusyOverlay exposes liveRegion semantics when busy', (
    tester,
  ) async {
    final busy = ValueNotifier<bool>(true);
    addTearDown(busy.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: BusyOverlay(isBusy: busy, child: const SizedBox.expand()),
      ),
    );

    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('ErrorRetryView exposes error semantics label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorRetryView(message: 'Falha ao carregar', onRetry: () {}),
        ),
      ),
    );

    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Erro: Falha ao carregar'), findsOneWidget);
    handle.dispose();
  });
}
