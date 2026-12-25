/// Declarative route definition carrying an isolated `KortexScope`.
///
/// SRP: describe path, name, per-entry providers, optional guards and the
/// widget builder. It does NOT build `go_router` objects directly (that is
/// `KortexRouter`'s job).
library;

import 'package:flutter/widgets.dart';
import 'package:kortex_state/kortex_state.dart';

import 'kortex_route_context.dart';

/// Builder receiving the route context alongside the [BuildContext].
typedef KortexRouteBuilder = Widget Function(
  BuildContext context,
  KortexRouteContext route,
);

/// Declarative route with an isolated scope per stack entry.
class KortexRoute {
  /// Creates a declarative route.
  const KortexRoute({
    required this.path,
    required this.builder,
    this.name,
    this.providers = const [],
    this.guards = const [],
    this.routes = const [],
  });

  /// Path template (e.g. `/users/:id`).
  final String path;

  /// Optional route name for named navigation.
  final String? name;

  /// Widget builder for the matched entry.
  final KortexRouteBuilder builder;

  /// Providers materialized in a `KortexScope` per stack entry.
  final List<KortexProvider<dynamic>> providers;

  /// Route-local guards evaluated after the router-level guards.
  final List<IKortexGuard> guards;

  /// Nested child routes.
  final List<KortexRoute> routes;
}
