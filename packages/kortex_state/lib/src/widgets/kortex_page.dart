/// `StatelessWidget` page with a scope-resolved controller.
///
/// SRP: resolve `TController` in the `KortexScope` and delegate to
/// `buildPage`. It does NOT manage state (that is the signals' job),
/// navigate or provide dependencies.
///
/// Patterns: Template Method (`build` calls `buildPage`).
/// Dependencies: Flutter + the `reactive`/`scope` layers (no global GetView).
library;

import 'package:flutter/widgets.dart';

import '../reactive/reactive.dart';
import '../scope/scope.dart';
import 'kortex_watch.dart';

/// Stateless page whose controller comes from the ancestor `KortexScope`.
///
/// The controller is watched during `build`, so replacing its provider
/// rebuilds the page with the new instance.
abstract class IKortexPage<TController extends IKortexController>
    extends StatelessWidget {
  /// Creates the page (no `StatefulWidget` for business state).
  const IKortexPage({super.key});

  /// Resolves the controller through `BuildContext` and watches for provider
  /// replacement (fails without a scope).
  TController controllerOf(BuildContext context) =>
      context.watchKortex<TController>();

  /// Builds the UI with the resolved [controller].
  Widget buildPage(BuildContext context, TController controller);

  @override
  Widget build(BuildContext context) =>
      buildPage(context, controllerOf(context));
}

/// Base widget for any Kortex subwidget that needs direct access to [controller]
/// via getter without receiving it as a constructor parameter.
///
/// Uses a weak-referenced [Expando] keyed by the widget instance so
/// [controller] is available to helper methods without leaking memory.
/// The provider is watched during `build`, so replacement resolves a fresh
/// controller before rebuilding the page.
abstract class KortexWidget<TController extends IKortexController>
    extends StatelessWidget {
  /// Creates the widget.
  const KortexWidget({super.key});

  static final Expando<Object> _controllers = Expando<Object>('kortex_widget');

  /// Resolved controller for the current build pass.
  TController get controller {
    final resolved = _controllers[this];
    if (resolved == null) {
      throw StateError('controller accessed before build() in $runtimeType.');
    }
    return resolved as TController;
  }

  /// When true (default), [build] wraps [buildPage] in a root [KortexWatch],
  /// preserving backward-compatible broad rebuild behavior.
  ///
  /// Override to false in pages/widgets that will manage granular watches/selectors
  /// themselves, avoiding an unnecessary root watch.
  bool get autoWatch => true;

  /// Builds the UI; [controller] is available directly on `this`.
  Widget buildPage(BuildContext context);

  @override
  Widget build(BuildContext context) {
    _controllers[this] = context.watchKortex<TController>();
    if (!autoWatch) {
      return buildPage(context);
    }
    return KortexWatch(
      builder: (BuildContext ctx, Widget? _) => buildPage(ctx),
    );
  }
}

/// Top-level Kortex page; shares the exact same mechanism as [KortexWidget].
abstract class KortexPage<TController extends IKortexController>
    extends KortexWidget<TController> {
  /// Creates the page.
  const KortexPage({super.key});
}
