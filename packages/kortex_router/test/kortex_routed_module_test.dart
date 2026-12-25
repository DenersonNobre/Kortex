import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_router/kortex_router.dart';

final class _FakeRepository implements IKortexRepository {
  const _FakeRepository(this.label);

  final String label;
}

final class _FakeRoutedModule extends IKortexRoutedModule {
  _FakeRoutedModule({required this.routes});

  @override
  final List<RouteBase> routes;

  @override
  List<KortexRepoProvider> get repositories => [
    bindRepo<IKortexRepository>((_) => const _FakeRepository('ready')),
  ];
}

void main() {
  test('IKortexRoutedModule extends IKortexModule and exposes routes', () {
    final routes = <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const SizedBox.shrink()),
    ];
    final module = _FakeRoutedModule(routes: routes);

    expect(module, isA<IKortexModule>());
    expect(module.routes, same(routes));
  });

  testWidgets(
    'buildKortexModuleRoute returns ShellRoute with module routes and KortexModuleScope',
    (tester) async {
      late final _FakeRoutedModule module;
      module = _FakeRoutedModule(
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (context, state) {
              final repo =
                  context.readKortex<IKortexRepository>() as _FakeRepository;
              return Text(repo.label, textDirection: TextDirection.ltr);
            },
          ),
        ],
      );

      final shellRoute = buildKortexModuleRoute(module);

      expect(shellRoute, isA<ShellRoute>());
      expect(shellRoute.routes, same(module.routes));

      final router = GoRouter(routes: <RouteBase>[shellRoute]);

      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.text('ready'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is KortexModuleScope && widget.module == module,
        ),
        findsOneWidget,
      );
    },
  );
}
