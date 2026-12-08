import 'package:flutter/widgets.dart';

import 'kortex_locale_controller.dart';

/// Escopo herdado que expõe um [KortexLocaleController] na árvore de widgets.
class KortexLocalizationScope extends InheritedNotifier<KortexLocaleController> {
  /// Cria um [KortexLocalizationScope] associado ao [controller].
  const KortexLocalizationScope({
    super.key,
    required KortexLocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Retorna o [KortexLocaleController] mais próximo ou `null` se ausente.
  static KortexLocaleController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<KortexLocalizationScope>()
        ?.notifier;
  }

  /// Retorna o [KortexLocaleController] mais próximo da árvore.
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

  /// Retorna o [KortexLocaleController] sem registrar dependência de rebuild.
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
