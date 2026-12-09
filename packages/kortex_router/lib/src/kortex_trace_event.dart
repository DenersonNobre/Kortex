/// Opt-in telemetry with a strict allowlist schema.
///
/// SRP: describe the only telemetry payload `kortex_router` may emit.
/// It does NOT persist, transport, or batch events — the host sink owns that.
///
/// Emission semantics (one user operation maps to one event):
/// - [KortexRouteTransitionType.push]: an entry was pushed onto a navigator.
/// - [KortexRouteTransitionType.go]: the stack was replaced declaratively
///   (`go`), observed as a removal batch and templated by the incoming route
///   when present.
/// - [KortexRouteTransitionType.pop]: the top entry was popped.
/// - [KortexRouteTransitionType.replace]: the top entry was replaced through
///   the imperative `Navigator` API. Note that `go_router` performs
///   `pushReplacement` as a declarative stack replacement, which surfaces
///   as [KortexRouteTransitionType.go].
/// - [KortexRouteTransitionType.redirect]: a guard applied a redirect
///   (decision event; the resulting stack change surfaces separately as
///   `go`).
/// - [KortexRouteTransitionType.branch]: the active shell branch changed
///   (templated by the static branch identifier, never the concrete URI).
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
