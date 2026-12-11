import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex/kortex.dart';

class _TestController extends IKortexController {
  final count = kortexSignal(0);

  void increment() {
    count.value++;
  }

  @override
  void dispose() {
    count.dispose();
    super.dispose();
  }
}

class _ResourceController extends IKortexController {
  _ResourceController(String value) {
    resource = autoDispose(kortexResource(() async => value));
  }

  late final KortexResource<String> resource;
}

class _ResourcePage extends IKortexPage<_ResourceController> {
  const _ResourcePage();

  @override
  Widget buildPage(BuildContext context, _ResourceController controller) {
    return KortexWatch(
      builder: (context, child) {
        final value = controller.resource.state.value.valueOrNull ?? 'loading';
        return Text(value, textDirection: TextDirection.ltr);
      },
    );
  }
}

class _ResourceWidget extends KortexWidget<_ResourceController> {
  const _ResourceWidget();

  @override
  Widget buildPage(BuildContext context) {
    final value = controller.resource.state.value.valueOrNull ?? 'loading';
    return Directionality(textDirection: TextDirection.ltr, child: Text(value));
  }
}

class _AutoWatchWidget extends KortexWidget<_TestController> {
  const _AutoWatchWidget();

  @override
  Widget buildPage(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text('widget:${controller.count.value}'),
    );
  }
}

class _AutoWatchPage extends KortexPage<_TestController> {
  const _AutoWatchPage();

  @override
  Widget buildPage(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text('page:${controller.count.value}'),
    );
  }
}

class _NoAutoWatchPage extends KortexPage<_TestController> {
  const _NoAutoWatchPage({required this.onBuild});

  final VoidCallback onBuild;

  @override
  bool get autoWatch => false;

  @override
  Widget buildPage(BuildContext context) {
    onBuild();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text('no-auto:${controller.count.value}'),
    );
  }
}

void main() {
  group('KortexWidget & KortexPage', () {
    test('controller antes da primeira build lança StateError', () {
      const widget = _AutoWatchWidget();

      expect(() => widget.controller, throwsStateError);
    });

    testWidgets(
      'KortexWidget resolves controller and rebuilds with autoWatch: true',
      (tester) async {
        final ctrl = _TestController();

        await tester.pumpWidget(
          KortexScope(
            providers: [KortexProvider<_TestController>(create: (_) => ctrl)],
            child: const _AutoWatchWidget(),
          ),
        );

        expect(find.text('widget:0'), findsOneWidget);

        ctrl.increment();
        await tester.pump();

        expect(find.text('widget:1'), findsOneWidget);
      },
    );

    testWidgets(
      'KortexPage resolves controller and rebuilds with autoWatch: true',
      (tester) async {
        final ctrl = _TestController();

        await tester.pumpWidget(
          KortexScope(
            providers: [KortexProvider<_TestController>(create: (_) => ctrl)],
            child: const _AutoWatchPage(),
          ),
        );

        expect(find.text('page:0'), findsOneWidget);

        ctrl.increment();
        await tester.pump();

        expect(find.text('page:1'), findsOneWidget);
      },
    );

    testWidgets(
      'KortexPage with autoWatch: false does not rebuild on signal change',
      (tester) async {
        final ctrl = _TestController();
        var builds = 0;

        await tester.pumpWidget(
          KortexScope(
            providers: [KortexProvider<_TestController>(create: (_) => ctrl)],
            child: _NoAutoWatchPage(onBuild: () => builds++),
          ),
        );

        expect(find.text('no-auto:0'), findsOneWidget);
        expect(builds, 1);

        ctrl.increment();
        await tester.pump();

        expect(find.text('no-auto:0'), findsOneWidget);
        expect(builds, 1);
      },
    );

    testWidgets('KortexPage resolves a replacement controller while mounted', (
      tester,
    ) async {
      var value = 'first';
      late StateSetter replaceProvider;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            replaceProvider = setState;
            return KortexScope(
              providers: [
                KortexProvider<_ResourceController>(
                  create: (_) => _ResourceController(value),
                ),
              ],
              child: const _ResourcePage(),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      try {
        expect(find.text('first'), findsOneWidget);

        replaceProvider(() => value = 'second');
        await tester.pumpAndSettle();

        expect(find.text('second'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    });

    testWidgets(
      'KortexWidget resolves a replacement controller while mounted',
      (tester) async {
        var value = 'first';
        late StateSetter replaceProvider;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              replaceProvider = setState;
              return KortexScope(
                providers: [
                  KortexProvider<_ResourceController>(
                    create: (_) => _ResourceController(value),
                  ),
                ],
                child: const _ResourceWidget(),
              );
            },
          ),
        );
        await tester.pumpAndSettle();
        try {
          expect(find.text('first'), findsOneWidget);

          replaceProvider(() => value = 'second');
          await tester.pumpAndSettle();

          expect(find.text('second'), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        }
      },
    );
  });
}
