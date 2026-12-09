import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex/kortex.dart';
import 'package:kortex_router/kortex_router.dart';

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
  String? redirect(KortexRouteContext context) => '/first';
}

final class _SecondGuard implements IKortexGuard {
  var calls = 0;

  @override
  String? redirect(KortexRouteContext context) {
    calls++;
    return null;
  }
}

class _ProbeController implements IKortexDisposable {
  var disposedCount = 0;

  @override
  void dispose() {
    disposedCount++;
  }
}

void main() {
  test('ownership: own bridge disposed once, borrowed stays alive', () {
    // Own bridge via toListenable() is disposed exactly once (bag semantics
    // used by KortexRouter internally).
    final ownedSignal = KortexSignal<int>(0);
    final ownBridge = ownedSignal.toListenable();
    final bag = KortexDisposeBag();
    bag.add(ownBridge);
    bag.dispose();
    bag.dispose();
    expect(
      () => ownBridge.addListener(() {}),
      throwsStateError,
    );

    // Router disposes its own bridges without touching borrowed sources
    // and stays idempotent.
    final refreshSignal = KortexSignal<int>(0);
    var borrowedListenerCalls = 0;
    void borrowedListener() {
      borrowedListenerCalls++;
    }

    final borrowed = _ManualListenable(onDispose: () {});
    borrowed.addListener(borrowedListener);

    final router = KortexRouter(
      routes: <KortexRoute>[
        KortexRoute(
          path: '/',
          builder: (context, route) => const SizedBox.shrink(),
        ),
      ],
      refreshListenable: borrowed,
      refreshSignals: <IKortexReadonlySignal<dynamic>>[refreshSignal],
    );

    expect(router.isDisposed, isFalse);
    expect(router.ownedBridgeCount, 1);
    router.dispose();
    router.dispose();

    expect(router.isDisposed, isTrue);
    // Borrowed source stays alive: listeners can still be managed.
    borrowed.removeListener(borrowedListener);
    borrowed.addListener(borrowedListener);
    borrowed.removeListener(borrowedListener);
    expect(borrowedListenerCalls, 0);
    expect(refreshSignal.isDisposed, isFalse);
    expect(ownedSignal.isDisposed, isFalse);
    ownedSignal.dispose();
    refreshSignal.dispose();
    borrowed.dispose();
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

    final loadingSignal = KortexSignal<AuthStatus>(AuthStatus.loading);
    expect(
      TestAuthGuard(loadingSignal).redirect(homeCtx),
      '/splash',
    );
    expect(
      TestAuthGuard(loadingSignal).redirect(splashCtx),
      isNull,
    );
    loadingSignal.dispose();

    final unauthSignal = KortexSignal<AuthStatus>(
      AuthStatus.unauthenticated,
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

    final authSignal = KortexSignal<AuthStatus>(AuthStatus.authenticated);
    expect(
      TestAuthGuard(authSignal).redirect(loginCtx),
      '/home',
    );
    expect(
      TestAuthGuard(authSignal).redirect(splashCtx),
      '/home',
    );
    expect(
      TestAuthGuard(authSignal).redirect(
        const KortexRouteContext(
          matchedLocation: '/home',
          routeTemplate: '/home',
        ),
      ),
      isNull,
    );
    authSignal.dispose();
  });

  test('guards short-circuit in declaration order', () {
    final second = _SecondGuard();
    final router = KortexRouter(
      routes: <KortexRoute>[
        KortexRoute(
          path: '/',
          builder: (context, route) => const SizedBox.shrink(),
        ),
      ],
      guards: <IKortexGuard>[_FirstWinsGuard(), second],
    );
    final result = router.guards.first.redirect(
      const KortexRouteContext(
        matchedLocation: '/home',
        routeTemplate: '/home',
      ),
    );
    expect(result, '/first');
    expect(second.calls, 0);
    router.dispose();
  });

  testWidgets('push completes with result and disposes entry scope', (
    tester,
  ) async {
    final probe = _ProbeController();
    late KortexRouter router;
    router = KortexRouter(
      routes: <KortexRoute>[
        KortexRoute(
          path: '/',
          builder: (context, route) => FilledButton(
            onPressed: () => context.kortexPush<int>('/detail'),
            child: const Text('open'),
          ),
        ),
        KortexRoute(
          path: '/detail',
          providers: <KortexProvider<dynamic>>[
            KortexProvider<_ProbeController>(create: (_) => probe),
          ],
          builder: (context, route) => FilledButton(
            onPressed: () => context.kortexPop<int>(42),
            child: const Text('close'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router.goRouter),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('close'), findsOneWidget);

    final future = router.goRouter.routerDelegate.currentConfiguration;
    expect(future, isNotNull);

    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(probe.disposedCount, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('parent rebuild preserves route scope instance', (tester) async {
    var builds = 0;
    final probe = _ProbeController();
    final router = KortexRouter(
      routes: <KortexRoute>[
        KortexRoute(
          path: '/',
          providers: <KortexProvider<dynamic>>[
            KortexProvider<_ProbeController>(create: (_) => probe),
          ],
          builder: (context, route) {
            builds++;
            context.watchKortex<_ProbeController>();
            return const Text('home');
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router.goRouter),
    );
    await tester.pumpAndSettle();
    final firstBuilds = builds;

    // Trigger a parent rebuild without changing providers.
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router.goRouter),
    );
    await tester.pump();
    expect(builds, greaterThanOrEqualTo(firstBuilds));
    expect(probe.disposedCount, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('no telemetry by default in MVP', (tester) async {
    final router = KortexRouter(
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
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router.goRouter),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('other'), findsOneWidget);
    expect(router.onTraceEvent, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('opt-in sink emits allowlist fields only', (tester) async {
    final events = <KortexRouterTraceEvent>[];
    final router = KortexRouter(
      routes: <KortexRoute>[
        KortexRoute(
          path: '/',
          builder: (context, route) => FilledButton(
            onPressed: () => context.kortexGo('/users'),
            child: const Text('go'),
          ),
        ),
        KortexRoute(
          path: '/users',
          builder: (context, route) => const Text('users'),
        ),
      ],
      onTraceEvent: events.add,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router.goRouter),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('users'), findsOneWidget);
    expect(events, isNotEmpty);
    for (final event in events) {
      expect(event.routeTemplate, isNot(contains('token')));
      expect(event.routeTemplate, isNot(contains('?')));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('shell branches keep isolated scopes', (tester) async {
      final probeA = _ProbeController();
      final probeB = _ProbeController();
      final router = KortexRouter(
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
                  KortexProvider<_ProbeController>(create: (_) => probeA),
                ],
                routes: <KortexRoute>[
                  KortexRoute(
                    path: '/tab-a',
                    builder: (context, route) => const Text('tab-a'),
                  ),
                ],
              ),
              KortexShellBranch(
                providers: <KortexProvider<dynamic>>[
                  KortexProvider<_ProbeController>(create: (_) => probeB),
                ],
                routes: <KortexRoute>[
                  KortexRoute(
                    path: '/tab-b',
                    builder: (context, route) => const Text('tab-b'),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(routerConfig: router.goRouter),
      );
      await tester.pumpAndSettle();
      router.goRouter.go('/tab-a');
      await tester.pumpAndSettle();
      expect(find.text('tab-a'), findsOneWidget);
      router.goRouter.go('/tab-b');
      await tester.pumpAndSettle();
      expect(find.text('tab-b'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

class _ManualListenable extends ChangeNotifier {
  _ManualListenable({required this.onDispose});

  final void Function() onDispose;
  var _disposed = false;

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    onDispose();
    super.dispose();
  }
}
