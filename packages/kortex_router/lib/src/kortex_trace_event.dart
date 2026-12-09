/// Opt-in telemetry with a strict allowlist schema.
///
/// SRP: describe the only telemetry payload `kortex_router` may emit.
/// It does NOT persist, transport, or batch events — the host sink owns that.
library;

/// Transition kinds reported in trace events.
enum KortexRouteTransitionType { push, go, pop, replace, redirect, branch }

/// Minimal trace event: only the stable template and the transition type.
///
/// Explicitly excluded: full URI, query parameters, fragments, `extra`.
class KortexRouterTraceEvent {
  /// Creates a trace event with the allowlist fields only.
  const KortexRouterTraceEvent({
    required this.routeTemplate,
    required this.transitionType,
  });

  /// Stable route template (e.g. `/users/:id`) or route name.
  final String routeTemplate;

  /// What kind of transition happened.
  final KortexRouteTransitionType transitionType;
}

/// Host-provided sink. Absence of a sink means zero emission.
typedef KortexTraceSink = void Function(KortexRouterTraceEvent event);
