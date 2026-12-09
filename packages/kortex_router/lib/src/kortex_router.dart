/// Configurable wrapper over `GoRouter` with isolated scopes and pure guards.
///
/// SRP: own the `GoRouter` instance, map [KortexRoute] definitions to
/// `go_router` routes with a `KortexScope` per stack entry, evaluate ordered
/// [IKortexGuard]s, and manage `toListenable()` bridge ownership. It does NOT
/// implement routing itself and emits no telemetry without an explicit sink.
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex/kortex.dart';

import 'kortex_route.dart';
import 'kortex_route_context.dart';
import 'kortex_shell_route.dart';
import 'kortex_trace_event.dart';

/// Observer emitting allowlist trace events for navigation transitions.
class _KortexTraceObserver extends NavigatorObserver {
  /// Creates an observer forwarding to [sink].
  _KortexTraceObserver(this.sink);

  /// Host sink (non-null when registered).
  final KortexTraceSink sink;

  String _template(Route<dynamic>? route) =>
      route?.settings.name ?? 'unknown';

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    sink(
      KortexRouterTraceEvent(
        routeTemplate: _template(route),
        transitionType: KortexRouteTransitionType.push,
      ),
    );
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    sink(
      KortexRouterTraceEvent(
        routeTemplate: _template(route),
        transitionType: KortexRouteTransitionType.pop,
      ),
    );
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    sink(
      KortexRouterTraceEvent(
        routeTemplate: _template(newRoute),
        transitionType: KortexRouteTransitionType.replace,
      ),
    );
  }
}

/// Configurable router wiring Kortex scopes and guards over `GoRouter`.
class KortexRouter implements IKortexDisposable {
  /// Creates the router and its underlying `GoRouter` immediately.
  KortexRouter({
    required List<KortexRoute> routes,
    List<IKortexGuard> guards = const [],
    List<KortexShellRoute> shells = const [],
    String? initialLocation,
    this.redirectLimit = 5,
    this.errorBuilder,
    Listenable? refreshListenable,
    List<IKortexReadonlySignal<dynamic>> refreshSignals = const [],
    KortexTraceSink? onTraceEvent,
  }) : routes = List.unmodifiable(routes),
       guards = List.unmodifiable(guards),
       shells = List.unmodifiable(shells),
       onTraceEvent = onTraceEvent {
    final List<KortexSignalListenable> owned = <KortexSignalListenable>[];
    for (final signal in refreshSignals) {
      owned.add(_bag.add(signal.toListenable()));
    }
    _ownBridgeCount = owned.length;
    final Listenable? effective = _mergeListenables(
      owned,
      refreshListenable,
    );
    final List<NavigatorObserver> observers = <NavigatorObserver>[];
    final KortexTraceSink? sink = onTraceEvent;
    if (sink != null) {
      observers.add(_KortexTraceObserver(sink));
    }
    _goRouter = GoRouter(
      initialLocation: initialLocation ?? routes.first.path,
      redirectLimit: redirectLimit,
      refreshListenable: effective,
      observers: observers,
      redirect: _redirect,
      errorBuilder: errorBuilder,
      routes: <RouteBase>[
        for (final route in routes) _mapRoute(route),
        for (final shell in shells) _mapShell(shell),
      ],
    );
  }

  /// Declarative routes (per-entry scope).
  final List<KortexRoute> routes;

  /// Router-level guards evaluated in order with short-circuit.
  final List<IKortexGuard> guards;

  /// Shell routes with per-branch scopes.
  final List<KortexShellRoute> shells;

  /// Maximum redirects before `go_router` aborts (delegated, native).
  final int redirectLimit;

  /// Explicit error page builder (failures route here, never swallowed).
  final Widget Function(BuildContext, GoRouterState)? errorBuilder;

  /// Opt-in telemetry sink (`null` means zero emission).
  final KortexTraceSink? onTraceEvent;

  final KortexDisposeBag _bag = KortexDisposeBag();
  late final GoRouter _goRouter;
  var _isDisposed = false;

  /// Underlying `GoRouter` for `MaterialApp.router(routerConfig: ...)`.
  GoRouter get goRouter => _goRouter;

  /// Whether [dispose] has run.
  bool get isDisposed => _isDisposed;

  /// Number of signal bridges owned by this router (disposed with it).
  int get ownedBridgeCount => _ownBridgeCount;
  int _ownBridgeCount = 0;

  Listenable? _mergeListenables(
    List<KortexSignalListenable> owned,
    Listenable? borrowed,
  ) {
    if (owned.isEmpty) {
      return borrowed;
    }
    if (borrowed == null) {
      if (owned.length == 1) {
        return owned.single;
      }
      return Listenable.merge(owned);
    }
    return Listenable.merge(<Listenable>[...owned, borrowed]);
  }

  String? _redirect(BuildContext context, GoRouterState state) {
    final KortexRouteContext routeContext = KortexRouteContext(
      matchedLocation: state.matchedLocation,
      routeTemplate: state.name ?? state.matchedLocation,
      pathParameters: Map<String, String>.unmodifiable(state.pathParameters),
      queryParameters: Map<String, String>.unmodifiable(
        state.uri.queryParameters,
      ),
      extra: state.extra,
    );
    for (final guard in guards) {
      final String? destination = guard.redirect(routeContext);
      if (destination == null) {
        continue;
      }
      if (destination == routeContext.matchedLocation) {
        continue;
      }
      onTraceEvent?.call(
        KortexRouterTraceEvent(
          routeTemplate: routeContext.routeTemplate,
          transitionType: KortexRouteTransitionType.redirect,
        ),
      );
      return destination;
    }
    return null;
  }

  RouteBase _mapRoute(
    KortexRoute route, {
    List<KortexProvider<dynamic>> inheritedProviders = const [],
  }) {
    final List<KortexProvider<dynamic>> effectiveProviders =
        <KortexProvider<dynamic>>[
          ...inheritedProviders,
          ...route.providers,
        ];
    return GoRoute(
      path: route.path,
      name: route.name ?? route.path,
      builder: (BuildContext context, GoRouterState state) {
        final KortexRouteContext routeContext = KortexRouteContext(
          matchedLocation: state.matchedLocation,
          routeTemplate: route.name ?? route.path,
          pathParameters: Map<String, String>.unmodifiable(
            state.pathParameters,
          ),
          queryParameters: Map<String, String>.unmodifiable(
            state.uri.queryParameters,
          ),
          extra: state.extra,
        );
        for (final guard in route.guards) {
          final String? destination = guard.redirect(routeContext);
          if (destination != null &&
              destination != routeContext.matchedLocation) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                context.go(destination);
              }
            });
            return const SizedBox.shrink();
          }
        }
        Widget child = Builder(
          builder: (BuildContext scopeContext) =>
              route.builder(scopeContext, routeContext),
        );
        if (effectiveProviders.isNotEmpty) {
          child = KortexScope(
            providers: effectiveProviders,
            child: child,
          );
        }
        return child;
      },
      routes: <RouteBase>[
        for (final child in route.routes)
          _mapRoute(child, inheritedProviders: effectiveProviders),
      ],
    );
  }

  RouteBase _mapShell(KortexShellRoute shell) {
    return StatefulShellRoute.indexedStack(
      builder:
          (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) {
            Widget child = navigationShell;
            if (shell.providers.isNotEmpty) {
              child = KortexScope(
                providers: shell.providers,
                child: child,
              );
            }
            return child;
          },
      branches: <StatefulShellBranch>[
        for (final branch in shell.branches)
          StatefulShellBranch(
            initialLocation: branch.initialLocation,
            routes: <RouteBase>[
              for (final route in branch.routes)
                _mapRoute(
                  route,
                  inheritedProviders: branch.providers,
                ),
            ],
          ),
      ],
    );
  }

  /// Disposes owned bridges exactly once; borrowed listenables stay alive.
  ///
  /// Idempotent: calling more than once has no effect.
  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    _goRouter.dispose();
    _bag.dispose();
  }
}
