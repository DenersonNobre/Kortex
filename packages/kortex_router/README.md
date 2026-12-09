# kortex_router

Optional `go_router` adapter for Kortex with per-entry `KortexScope`, pure tri-state guards, and opt-in telemetry.

`kortex` itself stays dependency-free. This package is the only place where `go_router` is allowed.

## Minimal setup

```dart
import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';
import 'package:kortex_router/kortex_router.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

final class AuthGuard implements IKortexGuard {
  AuthGuard(this.status);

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

void main() {
  final status = KortexSignal(AuthStatus.authenticated);
  final router = KortexRouter(
    routes: [
      KortexRoute(
        path: '/',
        builder: (context, route) => const HomePage(),
      ),
      KortexRoute(
        path: '/login',
        builder: (context, route) => const LoginPage(),
      ),
      KortexRoute(
        path: '/splash',
        builder: (context, route) => const SplashPage(),
      ),
      KortexRoute(
        path: '/home',
        providers: [
          KortexProvider<HomeController>(
            create: (scope) => HomeController(),
          ),
        ],
        builder: (context, route) => const HomePage(),
      ),
    ],
    guards: [AuthGuard(status)],
    refreshSignals: [status],
  );

  runApp(MaterialApp.router(routerConfig: router.goRouter));
}

class HomeController implements IKortexDisposable {
  @override
  void dispose() {}
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => context.kortexPush<int>('/login'),
          child: const Text('Login'),
        ),
      ),
    );
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => context.kortexPop<int>(42),
          child: const Text('Close'),
        ),
      ),
    );
  }
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Loading')));
  }
}
```

## Navigation

```dart
context.kortexGo('/home');
final result = await context.kortexPush<int>('/login');
context.kortexPop<int>(42);
```

`push` returns a `Future` completing with the pop result. `go` replaces the stack.

## Guards

Guards are pure functions evaluated inside the `go_router` redirect
pipeline — never in widget builders:

1. Router-level `guards` run first, in declaration order.
2. Route-local `KortexRoute.guards` run next, from the outermost matched
   route to the innermost one.
3. The first guard returning a destination different from the current
   location wins (short-circuit); same-location results are ignored.
4. Loop detection and `redirectLimit` are enforced by `go_router`; guard
   failures are routed to `errorBuilder`.

Tri-state example (`loading` never flashes `/login`):

```dart
enum AuthStatus { loading, authenticated, unauthenticated }

final class AuthGuard implements IKortexGuard {
  AuthGuard(this.status);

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
```

## Shell branches

```dart
KortexShellRoute(
  branches: [
    KortexShellBranch(
      providers: [KortexProvider<A>(create: (_) => A())],
      routes: [KortexRoute(path: '/tab-a', builder: (c, r) => const APage())],
    ),
    KortexShellBranch(
      providers: [KortexProvider<B>(create: (_) => B())],
      routes: [KortexRoute(path: '/tab-b', builder: (c, r) => const BPage())],
    ),
  ],
);
```

Each branch keeps its own scope at the branch boundary: a `ShellRoute`
wraps the branch navigator, so branch providers are created once per branch
lifetime and survive navigation between routes of the same branch. Route
entries keep their own isolated scopes for route-exclusive providers.

## Telemetry (opt-in only)

No event is emitted by default. Provide a sink to observe transitions:

```dart
final router = KortexRouter(
  routes: routes,
  onTraceEvent: (event) {
    // event.routeTemplate, event.transitionType — nothing else.
  },
);
```

The payload contains only `routeTemplate` and `transitionType`. Full URIs, query parameters, fragments, and `extra` are never emitted.

One user operation maps to one event:

| Operation | Event |
| --- | --- |
| `push` | `push` (incoming route template) |
| `go` (declarative stack replacement) | `go` (incoming route template) |
| `pop` | `pop` |
| imperative `Navigator.replace` | `replace` (`go_router` itself performs `pushReplacement` declaratively, so it surfaces as `go`) |
| guard redirect applied | `redirect`, followed by `go` for the stack effect |
| shell branch switch | `branch` (static branch identifier) |

`go_router` notifies root observers from nested shell navigators, so pushes
inside branches are observed as well.

## Ownership

- Borrowed `refreshListenable` instances are never disposed by the router.
- Bridges created from `refreshSignals` via `toListenable()` are owned by the router and disposed exactly once.
- `dispose()` is idempotent.
