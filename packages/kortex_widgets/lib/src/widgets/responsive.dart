import 'package:flutter/widgets.dart';

/// Breakpoints responsivos do ecossistema Kortex.
enum Breakpoint {
  compact,
  medium,
  expanded,
}

/// Utilitários para resolução de breakpoints a partir da largura disponível.
abstract final class Breakpoints {
  static const double mediumMinWidth = 600;
  static const double expandedMinWidth = 1024;

  /// Resolve o breakpoint a partir da largura disponível em pixels lógicos.
  static Breakpoint fromWidth(double width) {
    if (width < mediumMinWidth) {
      return Breakpoint.compact;
    }
    if (width < expandedMinWidth) {
      return Breakpoint.medium;
    }
    return Breakpoint.expanded;
  }
}

/// Extensão em [BuildContext] para consultar o breakpoint atual da viewport.
extension ResponsiveContext on BuildContext {
  Breakpoint get breakpoint =>
      Breakpoints.fromWidth(MediaQuery.sizeOf(this).width);

  bool get isCompact => breakpoint == Breakpoint.compact;
  bool get isMedium => breakpoint == Breakpoint.medium;
  bool get isExpanded => breakpoint == Breakpoint.expanded;
}

/// Widget responsivo baseado em [LayoutBuilder] com fallback progressivo.
class Responsive extends StatelessWidget {
  const Responsive({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
  });

  final WidgetBuilder compact;
  final WidgetBuilder? medium;
  final WidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) {
    // Usa LayoutBuilder em vez de MediaQuery para responder às restrições reais
    // do container pai (ex.: painéis laterais ou diálogos), não só da janela.
    return LayoutBuilder(
      builder: (context, constraints) {
        final bp = Breakpoints.fromWidth(constraints.maxWidth);
        return switch (bp) {
          Breakpoint.compact => compact(context),
          Breakpoint.medium => (medium ?? compact)(context),
          Breakpoint.expanded => (expanded ?? medium ?? compact)(context),
        };
      },
    );
  }
}
