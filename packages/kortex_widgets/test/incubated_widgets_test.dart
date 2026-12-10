import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_widgets/kortex_widgets.dart';

void main() {
  group('Breakpoints & Responsive', () {
    test('Breakpoints.fromWidth resolves compact, medium, and expanded', () {
      expect(Breakpoints.fromWidth(599), Breakpoint.compact);
      expect(Breakpoints.fromWidth(600), Breakpoint.medium);
      expect(Breakpoints.fromWidth(1023), Breakpoint.medium);
      expect(Breakpoints.fromWidth(1024), Breakpoint.expanded);
    });

    testWidgets(
      'Responsive renders builder matching constraints with fallback',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        Widget buildAtWidth(
          double width, {
          WidgetBuilder? medium,
          WidgetBuilder? expanded,
        }) {
          return MaterialApp(
            home: Center(
              child: SizedBox(
                width: width,
                height: 400,
                child: Responsive(
                  compact: (_) => const Text('compact'),
                  medium: medium,
                  expanded: expanded,
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(
          buildAtWidth(500, medium: (_) => const Text('medium')),
        );
        expect(find.text('compact'), findsOneWidget);

        await tester.pumpWidget(
          buildAtWidth(700, medium: (_) => const Text('medium')),
        );
        expect(find.text('medium'), findsOneWidget);

        await tester.pumpWidget(
          buildAtWidth(1100, medium: (_) => const Text('medium')),
        );
        expect(find.text('medium'), findsOneWidget);

        await tester.pumpWidget(
          buildAtWidth(
            1100,
            medium: (_) => const Text('medium'),
            expanded: (_) => const Text('expanded'),
          ),
        );
        expect(find.text('expanded'), findsOneWidget);
      },
    );
  });

  group('dataRowHoverColor', () {
    testWidgets(
      'returns primary with 0.10 alpha when hovered or pressed, null otherwise',
      (tester) async {
        late WidgetStateProperty<Color?> prop;
        late Color expected;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                prop = dataRowHoverColor(context);
                expected = Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.10);
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(prop.resolve({}), isNull);
        expect(prop.resolve({WidgetState.hovered}), expected);
        expect(prop.resolve({WidgetState.pressed}), expected);
      },
    );
  });

  group('ModulePageShell', () {
    testWidgets('renders title, search, actions, errorText, and body', (
      tester,
    ) async {
      String? searched;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModulePageShell(
              title: 'Pacientes',
              searchHint: 'Buscar paciente...',
              onSearchChanged: (v) => searched = v,
              actions: [
                ElevatedButton(onPressed: () {}, child: const Text('Novo')),
              ],
              errorText: 'Erro ao carregar',
              body: const Text('Lista de pacientes'),
            ),
          ),
        ),
      );

      expect(find.text('Pacientes'), findsOneWidget);
      expect(find.text('Buscar paciente...'), findsOneWidget);
      expect(find.text('Novo'), findsOneWidget);
      expect(find.text('Erro ao carregar'), findsOneWidget);
      expect(find.text('Lista de pacientes'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Ana');
      expect(searched, 'Ana');
    });
  });

  group('EmailField', () {
    testWidgets('renders label, errorText, and triggers onChanged', (
      tester,
    ) async {
      String? value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmailField(
              errorText: 'E-mail inválido',
              onChanged: (v) => value = v,
            ),
          ),
        ),
      );

      expect(find.text('E-mail'), findsOneWidget);
      expect(find.text('E-mail inválido'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'a@b.com');
      expect(value, 'a@b.com');
    });
  });

  group('PasswordField', () {
    testWidgets(
      'renders label, toggles visibility callback, and triggers onChanged',
      (tester) async {
        var toggled = false;
        String? value;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PasswordField(
                obscureText: true,
                onToggleVisibility: () => toggled = true,
                onChanged: (v) => value = v,
              ),
            ),
          ),
        );

        expect(find.text('Senha'), findsOneWidget);
        await tester.tap(find.byType(IconButton));
        expect(toggled, isTrue);

        await tester.enterText(find.byType(TextFormField), '123456');
        expect(value, '123456');
      },
    );
  });

  group('ErrorBoundary', () {
    test('install forwards FlutterError and preserves previous handler', () {
      final previousFlutterError = FlutterError.onError;
      final previousPlatformError = PlatformDispatcher.instance.onError;
      addTearDown(() {
        FlutterError.onError = previousFlutterError;
        PlatformDispatcher.instance.onError = previousPlatformError;
      });

      var previousCalled = false;
      FlutterError.onError = (_) => previousCalled = true;

      Object? capturedError;
      String? capturedSource;
      ErrorBoundary.install(
        onError: (error, stack, source) {
          capturedError = error;
          capturedSource = source;
        },
      );

      final exception = StateError('boom');
      FlutterError.reportError(FlutterErrorDetails(exception: exception));

      expect(capturedError, exception);
      expect(capturedSource, 'flutter_error');
      expect(previousCalled, isTrue);
    });
  });
}
