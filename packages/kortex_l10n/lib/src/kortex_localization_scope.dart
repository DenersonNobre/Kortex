import 'package:flutter/widgets.dart';

import 'kortex_locale_controller.dart';

/// Inherited scope that exposes a [KortexLocaleController] in the widget tree.
class KortexLocalizationScope
    extends InheritedNotifier<KortexLocaleController> {
  /// Creates a [KortexLocalizationScope] associated with [controller].
  const KortexLocalizationScope({
    super.key,
    required KortexLocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Returns the nearest [KortexLocaleController] or `null` if absent.
  static KortexLocaleController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<KortexLocalizationScope>()
        ?.notifier;
  }

  /// Returns the nearest [KortexLocaleController] in the tree.
  static KortexLocaleController of(BuildContext context) {
    final controller = maybeOf(context);
    if (controller == null) {
      throw FlutterError(
        'KortexLocalizationScope.of() called with a context that does not '
        'contain a KortexLocalizationScope.',
      );
    }
    return controller;
  }

  /// Returns the [KortexLocaleController] without registering a rebuild dependency.
  static KortexLocaleController readOf(BuildContext context) {
    final controller = context
        .getInheritedWidgetOfExactType<KortexLocalizationScope>()
        ?.notifier;
    if (controller == null) {
      throw FlutterError(
        'KortexLocalizationScope.readOf() called with a context that does not '
        'contain a KortexLocalizationScope.',
      );
    }
    return controller;
  }
}
