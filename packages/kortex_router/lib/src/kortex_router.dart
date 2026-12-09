/// Configurable wrapper over `GoRouter` with isolated scopes and pure guards.
///
/// SRP: own the `GoRouter` instance, map [KortexRoute] definitions to
/// `go_router` routes with a `KortexScope` per stack entry and a `KortexScope`
/// per shell branch, evaluate ordered [IKortexGuard]s inside the `GoRouter`
/// redirect pipeline, and manage `toListenable()` bridge ownership. It does
/// NOT implement routing itself and emits no telemetry without an explicit
/// sink.
///
/// Guard order: router-level [guards] run first (top-level redirect), then
/// route-local guards from the outermost matched route to the innermost one
/// (`go_router` evaluates parent redirects before sub-route redirects). Each
/// level short-circuits on the first non-null destination that differs from
/// the current location. Loop detection and [redirectLimit] are enforced by
/// `go_router` itself; guard failures are routed to [errorBuilder].
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex/kortex.dart';

import 'kortex_route.dart';
import 'kortex_route_context.dart';
import 'kortex_shell_route.dart';
import 'kortex_trace_event.dart';

/// Observer emitting allowlist trace events for navigation transitions.
///
/// Each `Navigator` update is coalesced per microtask into a single event:
/// a batch containing a declarative removal surfaces as one [KortexRouteTransitionType.go]
/// (templated by the incoming route when present); otherwise every callback
/// maps one-to-one (`didPush` to `push`, `didPop` to `pop`, `didReplace` to
/// `replace`). Redirect decisions are reported separately by the redirect
/// pipeline, so a guarded navigation may emit `redirect` followed by `go`.
class _KortexTraceObserver extends NavigatorObserver {
  /// Creates an observer forwarding to [sink].
  _KortexTraceObserver(this._sink);

  final KortexTraceSink _sink;
  final List<({KortexRouteTransitionType type, String template})> _pending =
      [];
  bool _flushScheduled = false;

  String _template(Route<dynamic>? route) =>
      route?.settings.name ?? 'unknown';

  void _record(KortexRouteTransitionType type, Route<dynamic>? route) {
    _pending.add((type: type, template: _template(route)));
    if (_flushScheduled) {
      return;
    }
    _flushScheduled = true;
    scheduleMicrotask(_flush);
  }

  void _flush() {
    _flushScheduled = false;
    if (_pending.isEmpty) {
      return;
    }
    final batch = List.of(_pending);
    _pending.clear();
    final removes = batch.where(
      (item) => item.type == KortexRouteTransitionType.go,
    );
    if (removes.isEmpty) {
      for (final item in batch) {
        _sink(
          KortexRouterTraceEvent(
            routeTemplate: item.template,
            transitionType: item.type,
          ),
        );
      }
      return;
    }
    final pushes = batch.where(
      (item) => item.type == KortexRouteTransitionType.push,
    );
    final template = pushes.isNotEmpty
        ? pushes.last.template
        : removes.last.template;
    _sink(
      KortexRouterTraceEvent(
        routeTemplate: template,
        transitionType: KortexRouteTransitionType.go,
      ),
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _record(KortexRouteTransitionType.push, route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _record(KortexRouteTransitionType.pop, route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _record(KortexRouteTransitionType.replace, newRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _record(KortexRouteTransitionType.go, route);
}

/// Reports branch switches of a `StatefulShellRoute` as `branch` events.
///
/// The reporter sits in the shell builder, whose state persists across branch
/// switches, and emits the static branch template (never concrete locations).
class _BranchReporter extends StatefulWidget {
  /// Creates a reporter for [shell] using [branches] as template source.
  const _BranchReporter({
    required this.shell,
    required this.branches,
    required this.sink,
    required this.child,
  });

  /// Active shell whose [StatefulNavigationShell.currentIndex] is watched.
  final StatefulNavigationShell shell;

  /// Branch descriptors used to resolve the static template per index.
  final List<KortexShellBranch> branches;

  /// Host sink (non-null; reporters only exist with opt-in telemetry).
  final KortexTraceSink sink;

  /// Shell content below the reporter.
  final Widget child;

  @override
  State<_BranchReporter> createState() => _BranchReporterState();
}

class _BranchReporterState extends State<_BranchReporter> {
  late int _lastIndex = widget.shell.currentIndex;

  String _branchTemplate(int index) {
    if (index < 0 || index >= widget.branches.length) {
      return 'unknown';
    }
    final branch = widget.branches[index];
    final initialLocation = branch.initialLocation;
    if (initialLocation != null) {
      return initialLocation;
    }
    if (branch.routes.isNotEmpty) {
      return branch.routes.first.path;
    }
    return 'unknown';
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.shell.currentIndex;
    if (currentIndex != _lastIndex) {
      _lastIndex = currentIndex;
      final template = _branchTemplate(currentIndex);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.sink(
          KortexRouterTraceEvent(
            routeTemplate: template,
            transitionType: KortexRouteTransitionType.branch,
          ),
        );
      });
    }
    return widget.child;
  }
}

/// Configurable router wiring Kortex scopes and guards over `GoRouter`.
class KortexRouter implements IKortexDisposable {
  /// Creates the router and its underlying `GoRouter` immediately.
  ///
  /// When [routes] is empty, the initial location is derived from the first
  /// shell branch ([KortexShellBranch.initialLocation] or its first route
  /// path). When neither routes nor shells provide a location, an
  /// [ArgumentError] is thrown.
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
      initialLocation:
          initialLocation ?? _deriveInitialLocation(routes, shells),
      redirectLimit: redirectLimit,
      refreshListenable: effective,
      observers: observers,
      redirect: _redirect,
      errorBuilder: errorBuilder,
      routes: <RouteBase>[
        for (final route in routes) _mapRoute(route, parentTemplate: ''),
        for (final shell in shells) _mapShell(shell, sink: sink),
      ],
    );
  }

  /// Declarative routes (per-entry scope).
  final List<KortexRoute> routes;

  /// Router-level guards evaluated first, in order with short-circuit.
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

  static String _deriveInitialLocation(
    List<KortexRoute> routes,
    List<KortexShellRoute> shells,
  ) {
    if (routes.isNotEmpty) {
      return routes.first.path;
    }
    for (final shell in shells) {
      for (final branch in shell.branches) {
        final initialLocation = branch.initialLocation;
        if (initialLocation != null) {
          return initialLocation;
        }
        if (branch.routes.isNotEmpty) {
          return branch.routes.first.path;
        }
      }
    }
    throw ArgumentError(
      'KortexRouter requires at least one route: pass a non-empty `routes` '
      'list, a shell branch with routes, or an explicit `initialLocation`.',
    );
  }

  static String _joinTemplate(String parentTemplate, String childPath) {
    if (childPath.startsWith('/')) {
      return childPath;
    }
    if (parentTemplate.isEmpty) {
      return '/$childPath';
    }
    return '$parentTemplate/$childPath';
  }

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

  static KortexRouteContext _contextFor(
    GoRouterState state, {
    required String routeTemplate,
  }) {
    return KortexRouteContext(
      matchedLocation: state.matchedLocation,
      routeTemplate: routeTemplate,
      pathParameters: Map<String, String>.unmodifiable(state.pathParameters),
      queryParameters: Map<String, String>.unmodifiable(
        state.uri.queryParameters,
      ),
      extra: state.extra,
    );
  }

  /// Evaluates a guard chain with short-circuit and same-location skip.
  ///
  /// Returns the first non-null destination differing from the current
  /// location, or `null` when navigation is allowed. Emits a `redirect`
  /// trace event only when a redirect is actually applied.
  String? _evaluateGuards(
    List<IKortexGuard> chain,
    KortexRouteContext routeContext,
  ) {
    for (final guard in chain) {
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

  String? _redirect(BuildContext context, GoRouterState state) {
    return _evaluateGuards(
      guards,
      _contextFor(
        state,
        routeTemplate: state.name ?? state.matchedLocation,
      ),
    );
  }

  RouteBase _mapRoute(KortexRoute route, {required String parentTemplate}) {
    final String template = _joinTemplate(parentTemplate, route.path);
    return GoRoute(
      path: route.path,
      name: route.name ?? template,
      redirect: route.guards.isEmpty
          ? null
          : (BuildContext context, GoRouterState state) => _evaluateGuards(
              route.guards,
              _contextFor(state, routeTemplate: template),
            ),
      builder: (BuildContext context, GoRouterState state) {
        final KortexRouteContext routeContext = _contextFor(
          state,
          routeTemplate: template,
        );
        Widget child = Builder(
          builder: (BuildContext scopeContext) =>
              route.builder(scopeContext, routeContext),
        );
        if (route.providers.isNotEmpty) {
          child = KortexScope(
            providers: route.providers,
            child: child,
          );
        }
        return child;
      },
      routes: <RouteBase>[
        for (final child in route.routes)
          _mapRoute(child, parentTemplate: template),
      ],
    );
  }

  /// Maps a shell branch to a `ShellRoute` boundary carrying branch providers.
  ///
  /// The `ShellRoute` page persists while any of its inner routes is active,
  /// so the branch `KortexScope` is created once per branch lifetime instead
  /// of once per route entry. Route entries keep their own isolated scopes
  /// for route-exclusive providers.
  RouteBase _mapBranch(KortexShellBranch branch) {
    Widget builder(
      BuildContext context,
      GoRouterState state,
      Widget child,
    ) {
      if (branch.providers.isEmpty) {
        return child;
      }
      return KortexScope(providers: branch.providers, child: child);
    }

    return ShellRoute(
      builder: builder,
      routes: <RouteBase>[
        for (final route in branch.routes)
          _mapRoute(route, parentTemplate: ''),
      ],
    );
  }

  RouteBase _mapShell(KortexShellRoute shell, {KortexTraceSink? sink}) {
    return StatefulShellRoute.indexedStack(
      builder:
          (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) {
            Widget child = navigationShell;
            if (sink != null) {
              child = _BranchReporter(
                shell: navigationShell,
                branches: shell.branches,
                sink: sink,
                child: child,
              );
            }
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
            routes: <RouteBase>[_mapBranch(branch)],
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
