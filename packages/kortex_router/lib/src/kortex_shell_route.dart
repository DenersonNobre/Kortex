/// Shell routes with an isolated scope per branch.
///
/// SRP: describe tab-like branches that keep their own state. It does NOT
/// implement navigation itself (mapped to `StatefulShellRoute` internally).
library;

import 'package:kortex/kortex.dart';

import 'kortex_route.dart';

/// Single branch inside a [KortexShellRoute].
class KortexShellBranch {
  /// Creates a branch with its own scope providers and routes.
  const KortexShellBranch({
    this.providers = const [],
    this.routes = const [],
    this.initialLocation,
  });

  /// Providers kept alive while the branch is alive.
  final List<KortexProvider<dynamic>> providers;

  /// Routes belonging to this branch.
  final List<KortexRoute> routes;

  /// Optional initial location for the branch.
  final String? initialLocation;
}

/// Shell grouping branches that preserve their own scope.
class KortexShellRoute {
  /// Creates a shell with per-branch scopes.
  const KortexShellRoute({
    required this.branches,
    this.providers = const [],
  });

  /// Branches of the shell.
  final List<KortexShellBranch> branches;

  /// Providers shared by all branches (outer scope).
  final List<KortexProvider<dynamic>> providers;
}
