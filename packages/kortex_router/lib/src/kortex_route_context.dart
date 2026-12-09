/// Immutable view of the matched route state passed to guards and builders.
///
/// SRP: carry only the data a guard or builder needs (locations and
/// parameters), without exposing the underlying `go_router` state object.
/// It does NOT perform navigation or own any lifecycle.
library;

/// Immutable snapshot of a matched route.
///
/// [matchedLocation] is the full location that matched (e.g. `/users/123`).
/// [routeTemplate] is the stable route pattern (e.g. `/users/:id`) used for
/// telemetry allowlists — never the full URI.
/// [pathParameters] and [queryParameters] are unmodifiable views.
/// [extra] is passed through untouched (never emitted in telemetry).
class KortexRouteContext {
  /// Creates an immutable route context snapshot.
  const KortexRouteContext({
    required this.matchedLocation,
    required this.routeTemplate,
    this.pathParameters = const <String, String>{},
    this.queryParameters = const <String, String>{},
    this.extra,
  });

  /// Full matched location (e.g. `/users/123`).
  final String matchedLocation;

  /// Stable route template (e.g. `/users/:id` or the route name).
  final String routeTemplate;

  /// Decoded path parameters.
  final Map<String, String> pathParameters;

  /// Decoded query parameters.
  final Map<String, String> queryParameters;

  /// Opaque extra object passed during navigation (never logged).
  final Object? extra;
}

/// Pure, deterministic guard evaluated during redirects.
///
/// Implementations MUST be side-effect free: no token refresh, no network
/// calls, no state mutation. Services and controllers own those concerns.
/// Guards are evaluated in declaration order; the first non-null result
/// short-circuits the chain. Returning the current [KortexRouteContext.matchedLocation]
/// means "no redirect".
abstract interface class IKortexGuard {
  /// Returns the redirect destination or `null` to allow navigation.
  String? redirect(KortexRouteContext context);
}
