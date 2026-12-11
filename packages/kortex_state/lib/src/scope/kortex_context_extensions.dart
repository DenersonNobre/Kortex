/// `BuildContext` extensions for resolution inside the `KortexScope`.
///
/// SRP: expose `read` (no subscription) and `watch` (with rebuild) as
/// context syntax. It does NOT resolve outside a `KortexScope` — without an
/// ancestor scope it throws a `StateError`.
///
/// Dependencies: `package:flutter/widgets.dart` + `kortex_scope.dart`.
library;

import 'package:flutter/widgets.dart';

import 'kortex_scope.dart';

/// Dependency reads from the `KortexScope` through `BuildContext`.
extension KortexContextReader on BuildContext {
  /// Resolves [T] without subscribing to provider changes.
  ///
  /// Use for one-off reads such as event handlers. A widget that must follow
  /// provider replacement should use [watchKortex] during `build`. A [Key]
  /// can reset local widget state when that identity changes, but does not
  /// make this read reactive.
  T readKortex<T>() =>
      KortexScope.resolveKortexDependency<T>(this, listen: false);

  /// Resolves [T] and subscribes to the visible scopes.
  ///
  /// Use during `build` when the caller must rebuild after provider
  /// replacement. This updates the resolved instance but preserves the
  /// caller's existing widget state; use a [Key] derived from the provider
  /// identity when that state should be discarded.
  T watchKortex<T>() =>
      KortexScope.resolveKortexDependency<T>(this, listen: true);
}
