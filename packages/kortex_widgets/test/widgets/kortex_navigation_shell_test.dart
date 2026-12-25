import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_widgets/kortex_widgets.dart';

void main() {
  group('KortexNavigationShell', () {
    testWidgets('renders initial tab at index 0 by default', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: KortexNavigationShell(
            destinations: [
              KortexNavDestination(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                page: Text('Home page'),
              ),
              KortexNavDestination(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings,
                label: 'Settings',
                page: Text('Settings page'),
              ),
            ],
          ),
        ),
      );

      final indexedStack = tester.widget<IndexedStack>(
        find.byType(IndexedStack),
      );
      expect(indexedStack.index, 0);
      expect(find.text('Home page'), findsOneWidget);
    });

    testWidgets('navigates to tapped destination', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: KortexNavigationShell(
            destinations: [
              KortexNavDestination(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                page: Text('Home page'),
              ),
              KortexNavDestination(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings,
                label: 'Settings',
                page: Text('Settings page'),
              ),
            ],
          ),
        ),
      );

      expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);

      await tester.tap(find.text('Settings'));
      await tester.pump();

      final indexedStack = tester.widget<IndexedStack>(
        find.byType(IndexedStack),
      );
      expect(indexedStack.index, 1);
      expect(find.text('Settings page'), findsOneWidget);
    });

    testWidgets('respects initialIndex', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: KortexNavigationShell(
            initialIndex: 1,
            destinations: [
              KortexNavDestination(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                page: Text('Home page'),
              ),
              KortexNavDestination(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings,
                label: 'Settings',
                page: Text('Settings page'),
              ),
            ],
          ),
        ),
      );

      final indexedStack = tester.widget<IndexedStack>(
        find.byType(IndexedStack),
      );
      expect(indexedStack.index, 1);
      expect(find.text('Settings page'), findsOneWidget);
    });
  });
}
