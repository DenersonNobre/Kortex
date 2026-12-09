import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex/kortex.dart';
import 'package:kortex_router/kortex_router.dart';

import 'support/disposable_lifecycle.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

final class TestAuthGuard implements IKortexGuard {
  TestAuthGuard(this.status);

  final IKortexReadonlySignal<AuthStatus> status;

  @override
  String? redirect(KortexRouteContext context) {
    return switch (status.peek()) {
      AuthStatus.loading => context.matchedLocation == '/splash'
          ? null
          : '/splash',
      AuthStatus.unauthenticated => context.matchedLocation == '/login'
          ? null
          : '/login',
      AuthStatus.authenticated =>
        (context.matchedLocation == '/login' ||
                context.matchedLocation == '/splash')
            ? '/home'
            : null,
    };
  }
}

final class _FirstWinsGuard implements IKortexGuard {
  @override
  String? redirect(KortexRouteContext context) =>
      context.matchedLocation == '/first' ? null : '/first';
}

final class _RecordingGuard implements IKortexGuard {
  final List<String> consultedFor = [];

  @override
  String? redirect(KortexRouteContext context) {
    consultedFor.add(context.matchedLocation);
    return null;
  }
}

final class _BranchProbe implements IProbeDisposable {
  var disposedCount = 0;

  @override
  bool get isDisposed => disposedCount > 0;

  @override
  void dispose() {
    disposedCount++;
  }
}

final class _RouteProbe implements IProbeDisposable {
  var disposedCount = 0;

  @override
  bool get isDisposed => disposedCount > 0;

  @override
  void dispose() {
    disposedCount++;
  }
}

Future<void> _pumpRouter(WidgetTester tester, KortexRouter router) async {
  await tester.pumpWidget(
    MaterialApp.router(routerConfig: router.goRouter),
  );
  await tester.pumpAndSettle();
}

Future<void> _unmountAndDispose(
  WidgetTester tester,
  KortexRouter router,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  router.dispose();
}

void main() {
  test('ownership: own bridge disposed once, borrowed stays alive', () {
    final ownedSignal = track(KortexSignal<int>(0));
    final ownBridge = ownedSignal.toListenable();
    final bag = KortexDisposeBag();
    bag.add(ownBridge);
    bag.dispose();
    bag.dispose();
    expect(
      () => ownBridge.addListener(() {}),
      throwsStateError,
    );

    final refreshSignal = track(KortexSignal<int>(0));
    final borrowed = _ManualListenable();
    void borrowedListener() {}
    borrowed.addListener(borrowedListener);

    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => const SizedBox.shrink(),
          ),
        ],
        refreshListenable: borrowed,
        refreshSignals: <IKortexReadonlySignal<dynamic>>[refreshSignal],
      ),
    );
    addTearDown(router.dispose);

    expect(router.isDisposed, isFalse);
    expect(router.ownedBridgeCount, 1);
    router.dispose();
    router.dispose();

    expect(router.isDisposed, isTrue);
    borrowed.removeListener(borrowedListener);
    expect(refreshSignal.isDisposed, isFalse);
    expect(ownedSignal.isDisposed, isFalse);
    ownedSignal.dispose();
    refreshSignal.dispose();
    borrowed.dispose();
    bag.dispose();
  });

  test('guards tri-state redirect deterministically', () {
    const splashCtx = KortexRouteContext(
      matchedLocation: '/splash',
      routeTemplate: '/splash',
    );
    const homeCtx = KortexRouteContext(
      matchedLocation: '/home',
      routeTemplate: '/home',
    );
    const loginCtx = KortexRouteContext(
      matchedLocation: '/login',
      routeTemplate: '/login',
    );

    final loadingSignal = track(KortexSignal<AuthStatus>(AuthStatus.loading));
    expect(
      TestAuthGuard(loadingSignal).redirect(homeCtx),
      '/splash',
    );
    expect(
      TestAuthGuard(loadingSignal).redirect(splashCtx),
      isNull,
    );
    loadingSignal.dispose();

    final unauthSignal = track(
      KortexSignal<AuthStatus>(AuthStatus.unauthenticated),
    );
    expect(
      TestAuthGuard(unauthSignal).redirect(homeCtx),
      '/login',
    );
    expect(
      TestAuthGuard(unauthSignal).redirect(loginCtx),
      isNull,
    );
    unauthSignal.dispose();

    final authSignal = track(
      KortexSignal<AuthStatus>(AuthStatus.authenticated),
    );
    expect(
      TestAuthGuard(authSignal).redirect(loginCtx),
      '/home',
    );
    expect(
      TestAuthGuard(authSignal).redirect(splashCtx),
      '/home',
    );
    expect(
      TestAuthGuard(authSignal).redirect(homeCtx),
      isNull,
    );
    authSignal.dispose();
  });

  test('empty routes without shells throw ArgumentError', () {
    expect(
      () => KortexRouter(routes: const []),
      throwsArgumentError,
    );
  });

  test('shell-only config derives initial location from first branch', () {
    final router = track(
      KortexRouter(
        routes: const [],
        shells: const [
          KortexShellRoute(
            branches: [
              KortexShellBranch(
                routes: [
                  KortexRoute(
                    path: '/tab-a',
                    builder: _placeholderBuilder,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    addTearDown(router.dispose);
    expect(router.isDisposed, isFalse);
    router.dispose();
  });

  testWidgets('global guards short-circuit through the real pipeline', (
    tester,
  ) async {
    final second = _RecordingGuard();
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => const Text('root'),
          ),
          KortexRoute(
            path: '/first',
            builder: (context, route) => const Text('first'),
          ),
        ],
        guards: <IKortexGuard>[_FirstWinsGuard(), second],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);

    expect(find.text('first'), findsOneWidget);
    expect(second.consultedFor, isNot(contains('/')));
    await _unmountAndDispose(tester, router);
  });

  testWidgets('push completes with result and disposes entry scope', (
    tester,
  ) async {
    final created = <_RouteProbe>[];
    Future<int?>? pushed;
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => FilledButton(
              onPressed: () {
                pushed = context.kortexPush<int>('/detail');
              },
              child: const Text('open'),
            ),
          ),
          KortexRoute(
            path: '/detail',
            providers: <KortexProvider<dynamic>>[
              KortexProvider<_RouteProbe>(
                create: (_) {
                  final probe = track(_RouteProbe());
                  created.add(probe);
                  return probe;
                },
              ),
            ],
            builder: (context, route) => FilledButton(
              onPressed: () => context.kortexPop<int>(42),
              child: const Text('close'),
            ),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('close'), findsOneWidget);
    expect(created, hasLength(1));

    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(await pushed, 42);
    expect(created.single.disposedCount, 1);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('duplicate push creates isolated scopes', (tester) async {
    final created = <_RouteProbe>[];
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => FilledButton(
              onPressed: () => context.kortexPush<int>('/item'),
              child: const Text('open'),
            ),
          ),
          KortexRoute(
            path: '/item',
            providers: <KortexProvider<dynamic>>[
              KortexProvider<_RouteProbe>(
                create: (_) {
                  final probe = track(_RouteProbe());
                  created.add(probe);
                  return probe;
                },
              ),
            ],
            builder: (context, route) => FilledButton(
              onPressed: () => context.kortexPush<int>('/item'),
              child: const Text('again'),
            ),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('again'));
    await tester.pumpAndSettle();
    expect(created, hasLength(2));
    expect(identical(created[0], created[1]), isFalse);

    router.goRouter.pop();
    await tester.pumpAndSettle();
    expect(created[1].disposedCount, 1);
    expect(created[0].disposedCount, 0);

    router.goRouter.pop();
    await tester.pumpAndSettle();
    expect(created[0].disposedCount, 1);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('pushReplacement disposes replaced scope', (tester) async {
    final createdA = <_RouteProbe>[];
    final createdB = <_RouteProbe>[];
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => FilledButton(
              onPressed: () => context.kortexPush<int>('/a'),
              child: const Text('open-a'),
            ),
          ),
          KortexRoute(
            path: '/a',
            providers: <KortexProvider<dynamic>>[
              KortexProvider<_RouteProbe>(
                create: (_) {
                  final probe = track(_RouteProbe());
                  createdA.add(probe);
                  return probe;
                },
              ),
            ],
            builder: (context, route) => FilledButton(
              onPressed: () =>
                  GoRouter.of(context).pushReplacement<int>('/b'),
              child: const Text('replace-b'),
            ),
          ),
          KortexRoute(
            path: '/b',
            providers: <KortexProvider<dynamic>>[
              KortexProvider<_RouteProbe>(
                create: (_) {
                  final probe = track(_RouteProbe());
                  createdB.add(probe);
                  return probe;
                },
              ),
            ],
            builder: (context, route) => const Text('page-b'),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    await tester.tap(find.text('open-a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('replace-b'));
    await tester.pumpAndSettle();
    expect(find.text('page-b'), findsOneWidget);
    expect(createdA.single.disposedCount, 1);
    expect(createdB, hasLength(1));
    expect(createdB.single.disposedCount, 0);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('initialLocation deep-link creates exactly one scope', (
    tester,
  ) async {
    final created = <_RouteProbe>[];
    final router = track(
      KortexRouter(
        initialLocation: '/detail',
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => const Text('root'),
          ),
          KortexRoute(
            path: '/detail',
            providers: <KortexProvider<dynamic>>[
              KortexProvider<_RouteProbe>(
                create: (_) {
                  final probe = track(_RouteProbe());
                  created.add(probe);
                  return probe;
                },
              ),
            ],
            builder: (context, route) => const Text('detail'),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    expect(find.text('detail'), findsOneWidget);
    expect(created, hasLength(1));
    expect(created.single.disposedCount, 0);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('parent rebuild preserves route scope instance', (tester) async {
    final created = <_RouteProbe>[];
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            providers: <KortexProvider<dynamic>>[
              KortexProvider<_RouteProbe>(
                create: (_) {
                  final probe = track(_RouteProbe());
                  created.add(probe);
                  return probe;
                },
              ),
            ],
            builder: (context, route) {
              context.watchKortex<_RouteProbe>();
              return const Text('home');
            },
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router.goRouter),
    );
    await tester.pump();
    expect(created, hasLength(1));
    expect(created.single.disposedCount, 0);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('local guard redirects inside the redirect pipeline', (
    tester,
  ) async {
    final allow = track(KortexSignal<bool>(false));
    final router = track(
      KortexRouter(
        initialLocation: '/protected',
        routes: <KortexRoute>[
          KortexRoute(
            path: '/protected',
            guards: [
              _FlagGuard(allow, fallback: '/login'),
            ],
            builder: (context, route) => const Text('protected'),
          ),
          KortexRoute(
            path: '/login',
            builder: (context, route) => const Text('login'),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    expect(find.text('login'), findsOneWidget);
    expect(find.text('protected'), findsNothing);
    allow.dispose();
    await _unmountAndDispose(tester, router);
  });

  testWidgets('local guard cycle reaches the error builder', (tester) async {
    final router = track(
      KortexRouter(
        initialLocation: '/a',
        redirectLimit: 3,
        errorBuilder: (context, state) => const Text('router-error'),
        routes: <KortexRoute>[
          KortexRoute(
            path: '/a',
            guards: [const _FixedGuard('/b')],
            builder: (context, route) => const Text('page-a'),
          ),
          KortexRoute(
            path: '/b',
            guards: [const _FixedGuard('/a')],
            builder: (context, route) => const Text('page-b'),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    expect(find.text('router-error'), findsOneWidget);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('guard failure is routed to the error builder', (tester) async {
    final router = track(
      KortexRouter(
        initialLocation: '/broken',
        errorBuilder: (context, state) => const Text('router-error'),
        routes: <KortexRoute>[
          KortexRoute(
            path: '/broken',
            guards: [const _ThrowingGuard()],
            builder: (context, route) => const Text('broken'),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    expect(find.text('router-error'), findsOneWidget);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('branch scopes persist within a branch', (tester) async {
    final branchProbes = <_BranchProbe>[];
    final routeProbes = <_RouteProbe>[];
    KortexProvider<_RouteProbe> routeProbeProvider() {
      return KortexProvider<_RouteProbe>(
        create: (_) {
          final probe = track(_RouteProbe());
          routeProbes.add(probe);
          return probe;
        },
      );
    }

    Widget branchReader(String label) {
      return Builder(
        builder: (context) {
          context.watchKortex<_BranchProbe>();
          context.watchKortex<_RouteProbe>();
          return Text(label);
        },
      );
    }

    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => const Text('root'),
          ),
        ],
        shells: <KortexShellRoute>[
          KortexShellRoute(
            branches: <KortexShellBranch>[
              KortexShellBranch(
                providers: <KortexProvider<dynamic>>[
                  KortexProvider<_BranchProbe>(
                    create: (_) {
                      final probe = track(_BranchProbe());
                      branchProbes.add(probe);
                      return probe;
                    },
                  ),
                ],
                routes: <KortexRoute>[
                  KortexRoute(
                    path: '/tab-a',
                    providers: <KortexProvider<dynamic>>[
                      routeProbeProvider(),
                    ],
                    builder: (context, route) => branchReader('tab-a'),
                  ),
                  KortexRoute(
                    path: '/tab-a/detail',
                    providers: <KortexProvider<dynamic>>[
                      routeProbeProvider(),
                    ],
                    builder: (context, route) =>
                        branchReader('tab-a-detail'),
                  ),
                ],
              ),
              KortexShellBranch(
                providers: <KortexProvider<dynamic>>[
                  KortexProvider<_BranchProbe>(
                    create: (_) {
                      final probe = track(_BranchProbe());
                      branchProbes.add(probe);
                      return probe;
                    },
                  ),
                ],
                routes: <KortexRoute>[
                  KortexRoute(
                    path: '/tab-b',
                    providers: <KortexProvider<dynamic>>[
                      routeProbeProvider(),
                    ],
                    builder: (context, route) => branchReader('tab-b'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    router.goRouter.go('/tab-a');
    await tester.pumpAndSettle();
    expect(find.text('tab-a'), findsOneWidget);
    expect(branchProbes, hasLength(1));
    final branchA = branchProbes.single;

    router.goRouter.go('/tab-a/detail');
    await tester.pumpAndSettle();
    expect(find.text('tab-a-detail'), findsOneWidget);
    expect(branchProbes, hasLength(1));
    expect(identical(branchProbes.single, branchA), isTrue);

    router.goRouter.go('/tab-b');
    await tester.pumpAndSettle();
    expect(find.text('tab-b'), findsOneWidget);
    expect(branchProbes, hasLength(2));

    router.goRouter.go('/tab-a/detail');
    await tester.pumpAndSettle();
    expect(find.text('tab-a-detail'), findsOneWidget);
    expect(branchProbes, hasLength(2));
    expect(branchA.disposedCount, 0);

    router.goRouter.go('/');
    await tester.pumpAndSettle();
    expect(find.text('root'), findsOneWidget);
    for (final probe in branchProbes) {
      expect(probe.disposedCount, 1);
    }
    for (final probe in routeProbes) {
      expect(probe.disposedCount, 1);
    }
    await _unmountAndDispose(tester, router);
  });

  testWidgets('no telemetry by default in MVP', (tester) async {
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => FilledButton(
              onPressed: () => context.kortexGo('/other'),
              child: const Text('go'),
            ),
          ),
          KortexRoute(
            path: '/other',
            builder: (context, route) => const Text('other'),
          ),
        ],
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('other'), findsOneWidget);
    expect(router.onTraceEvent, isNull);
    await _unmountAndDispose(tester, router);
  });

  testWidgets('telemetry reports push, go, pop and replace', (tester) async {
    final events = <KortexRouterTraceEvent>[];
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            builder: (context, route) => FilledButton(
              onPressed: () => context.kortexGo('/users'),
              child: const Text('go-users'),
            ),
          ),
          KortexRoute(
            path: '/users',
            builder: (context, route) => FilledButton(
              onPressed: () => context.kortexPush<int>('/detail'),
              child: const Text('push-detail'),
            ),
          ),
          KortexRoute(
            path: '/detail',
            builder: (context, route) => FilledButton(
              onPressed: () =>
                  GoRouter.of(context).pushReplacement<int>('/users'),
              child: const Text('replace-users'),
            ),
          ),
        ],
        onTraceEvent: events.add,
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    events.clear();

    await tester.tap(find.text('go-users'));
    await tester.pumpAndSettle();
    expect(find.text('push-detail'), findsOneWidget);
    expect(
      events.map((event) => event.transitionType).toList(),
      [KortexRouteTransitionType.go],
    );
    expect(events.single.routeTemplate, '/users');

    await tester.tap(find.text('push-detail'));
    await tester.pumpAndSettle();
    expect(find.text('replace-users'), findsOneWidget);
    expect(events.last.transitionType, KortexRouteTransitionType.push);
    expect(events.last.routeTemplate, '/detail');

    await tester.tap(find.text('replace-users'));
    await tester.pumpAndSettle();
    expect(find.text('push-detail'), findsOneWidget);
    // go_router performs pushReplacement as a declarative stack
    // replacement, so it surfaces as `go` like `go` does.
    expect(events.last.transitionType, KortexRouteTransitionType.go);
    expect(events.last.routeTemplate, '/users');

    router.goRouter.pop();
    await tester.pumpAndSettle();
    expect(events.last.transitionType, KortexRouteTransitionType.pop);

    for (final event in events) {
      expect(event.routeTemplate, isNot(contains('?')));
    }
    await _unmountAndDispose(tester, router);
  });

  testWidgets('telemetry reports redirect decisions and branch switches', (
    tester,
  ) async {
    final events = <KortexRouterTraceEvent>[];
    final allow = track(KortexSignal<bool>(false));
    final router = track(
      KortexRouter(
        routes: <KortexRoute>[
          KortexRoute(
            path: '/',
            guards: [
              _FlagGuard(allow, fallback: '/login'),
            ],
            builder: (context, route) => const Text('root'),
          ),
          KortexRoute(
            path: '/login',
            builder: (context, route) => const Text('login'),
          ),
        ],
        shells: const [
          KortexShellRoute(
            branches: [
              KortexShellBranch(
                routes: [
                  KortexRoute(
                    path: '/tab-a',
                    builder: _branchPlaceholder,
                  ),
                ],
              ),
              KortexShellBranch(
                routes: [
                  KortexRoute(
                    path: '/tab-b',
                    builder: _branchPlaceholder,
                  ),
                ],
              ),
            ],
          ),
        ],
        onTraceEvent: events.add,
      ),
    );
    addTearDown(router.dispose);

    await _pumpRouter(tester, router);
    expect(find.text('login'), findsOneWidget);
    expect(
      events
          .where(
            (event) =>
                event.transitionType == KortexRouteTransitionType.redirect,
          )
          .map((event) => event.routeTemplate),
      contains('/'),
    );
    events.clear();

    router.goRouter.go('/tab-a');
    await tester.pumpAndSettle();
    router.goRouter.go('/tab-b');
    await tester.pumpAndSettle();
    final branchEvents = events
        .where(
          (event) =>
              event.transitionType == KortexRouteTransitionType.branch,
        )
        .toList();
    expect(branchEvents, isNotEmpty);
    expect(
      branchEvents.map((event) => event.routeTemplate),
      contains('/tab-b'),
    );
    allow.dispose();
    await _unmountAndDispose(tester, router);
  });
}

Widget _branchPlaceholder(BuildContext context, KortexRouteContext route) =>
    Text('branch:${route.routeTemplate}');

Widget _placeholderBuilder(BuildContext context, KortexRouteContext route) =>
    const SizedBox.shrink();

final class _FlagGuard implements IKortexGuard {
  _FlagGuard(this.allow, {required this.fallback});

  final IKortexReadonlySignal<bool> allow;
  final String fallback;

  @override
  String? redirect(KortexRouteContext context) =>
      allow.peek() ? null : fallback;
}

final class _FixedGuard implements IKortexGuard {
  const _FixedGuard(this.destination);

  final String destination;

  @override
  String? redirect(KortexRouteContext context) => destination;
}

final class _ThrowingGuard implements IKortexGuard {
  const _ThrowingGuard();

  @override
  String? redirect(KortexRouteContext context) =>
      throw StateError('guard failure');
}

class _ManualListenable extends ChangeNotifier {
  var _disposed = false;

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    super.dispose();
  }
}
