import 'package:flutter/widgets.dart';

/// Responsive breakpoints for the Kortex ecosystem.
enum Breakpoint {
  compact,
  medium,
  expanded,
}

/// Utilities for resolving breakpoints from the available width.
abstract final class Breakpoints {
  static const double mediumMinWidth = 600;
  static const double expandedMinWidth = 1024;

  /// Resolves the breakpoint from the available width in logical pixels.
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

/// Extension on [BuildContext] to query the current viewport breakpoint.
extension ResponsiveContext on BuildContext {
  Breakpoint get breakpoint =>
      Breakpoints.fromWidth(MediaQuery.sizeOf(this).width);

  bool get isCompact => breakpoint == Breakpoint.compact;
  bool get isMedium => breakpoint == Breakpoint.medium;
  bool get isExpanded => breakpoint == Breakpoint.expanded;
}

/// Responsive widget based on [LayoutBuilder] with progressive fallback.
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
    // Uses LayoutBuilder instead of MediaQuery to respond to the actual
    // parent container constraints (e.g., side panels or dialogs), not just the window.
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
