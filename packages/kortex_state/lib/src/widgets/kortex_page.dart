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

/// Base widget for any Kortex subwidget that needs direct access to [controller]
/// via getter without receiving it as a constructor parameter.
abstract class IKortexWidget<TController extends IKortexController>
    extends StatelessWidget {
  /// Creates the widget.
  const IKortexWidget({super.key});

  static final Expando<Object> _controllers = Expando<Object>('kortex_widget');

  /// Resolved controller for the current build pass.
  TController get controller {
    final resolved = _controllers[this];
    if (resolved == null) {
      throw StateError('controller accessed before build() in $runtimeType.');
    }
    return resolved as TController;
  }

  /// When true (default), [build] wraps [buildPage] in a root [KortexWatch].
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

/// Top-level Kortex page; shares the exact same mechanism as [IKortexWidget].
abstract class IKortexPage<TController extends IKortexController>
    extends IKortexWidget<TController> {
  /// Creates the page.
  const IKortexPage({super.key});
}
