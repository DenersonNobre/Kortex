String appTestTemplate(String appName) =>
    '''
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:$appName/app/app.dart';
import 'package:$appName/app/app_bootstrap.dart';

void main() {
  // Smoke test verifying the default counter UI increments via Kortex state.
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(AppBootstrap.buildRoot(const App()));

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  // Verifies the AppBar theme toggle switches between light and dark modes.
  testWidgets('Theme toggle updates MaterialApp brightness', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AppBootstrap.buildRoot(const App()));

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode), findsOneWidget);
  });
}
''';
