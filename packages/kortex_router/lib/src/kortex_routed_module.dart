/// Routed module contract and `go_router` bridge.
///
/// SRP: declare a Kortex module that also owns its `go_router` routes, and
/// build a `ShellRoute` that mounts a `KortexModuleScope` for those routes.
/// It does NOT own navigation state, DI registration, or app composition.
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex_state/kortex_state.dart';

/// Feature module that declares its `go_router` routes.
abstract class IKortexRoutedModule extends IKortexModule {
  /// Creates a routed module declaration.
  const IKortexRoutedModule();

  /// Routes owned by this module.
  List<RouteBase> get routes;
}

/// Builds a [ShellRoute] that scopes [module] providers around [module.routes].
ShellRoute buildKortexModuleRoute(IKortexRoutedModule module) {
  return ShellRoute(
    routes: module.routes,
    builder: (BuildContext context, GoRouterState state, Widget child) {
      return KortexModuleScope(module: module, child: child);
    },
  );
}

/// Convenience alias for [buildKortexModuleRoute].
ShellRoute moduleRoute(IKortexRoutedModule module) =>
    buildKortexModuleRoute(module);
