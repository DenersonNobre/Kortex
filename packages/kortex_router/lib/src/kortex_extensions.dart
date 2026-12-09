/// Idiomatic navigation extensions over `go_router`.
///
/// SRP: offer short `kortex`-prefixed helpers delegating to `GoRouter`.
/// They do NOT manage scopes, guards, or telemetry directly.
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Navigation helpers on [BuildContext] delegating to `GoRouter`.
extension KortexRouterContext on BuildContext {
  /// Replaces the stack with [location] (declarative `go`).
  void kortexGo(String location, {Object? extra}) =>
      GoRouter.of(this).go(location, extra: extra);

  /// Pushes [location] and completes with the pop result.
  Future<T?> kortexPush<T extends Object?>(
    String location, {
    Object? extra,
  }) => GoRouter.of(this).push<T>(location, extra: extra);

  /// Pops the current entry with an optional [result].
  void kortexPop<T extends Object?>([T? result]) =>
      GoRouter.of(this).pop<T>(result);
}
