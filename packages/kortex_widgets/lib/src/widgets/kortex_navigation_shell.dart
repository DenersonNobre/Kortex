import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

/// Immutable destination descriptor for [KortexNavigationShell].
///
/// SRP: carry the visual metadata and page widget for one navigation slot.
/// It does NOT own navigation state or lifecycle.
class KortexNavDestination {
  /// Creates a navigation destination.
  const KortexNavDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    required this.page,
  });

  /// Icon displayed when this destination is not selected.
  final IconData icon;

  /// Icon displayed when this destination is selected.
  ///
  /// Falls back to [icon] when null.
  final IconData? selectedIcon;

  /// Text label shown in the navigation bar.
  final String label;

  /// Page widget rendered for this destination.
  final Widget page;
}

/// Bottom-navigation shell that manages the active index with Kortex state.
///
/// SRP: own the active tab index as a [KortexSignal] provided through a
/// [KortexScope] and rebuild the shell reactively with [KortexWatch]. It does
/// NOT create routes or own the destination pages.
class KortexNavigationShell extends StatefulWidget {
  /// Creates a navigation shell.
  const KortexNavigationShell({
    super.key,
    required this.destinations,
    this.initialIndex = 0,
  });

  /// Destinations displayed in the navigation bar and indexed stack.
  final List<KortexNavDestination> destinations;

  /// Initial active destination index.
  final int initialIndex;

  @override
  State<KortexNavigationShell> createState() => _KortexNavigationShellState();
}

class _KortexNavigationShellState extends State<KortexNavigationShell> {
  late final KortexProvider<KortexSignal<int>> _indexProvider;

  @override
  void initState() {
    super.initState();
    _indexProvider = KortexProvider<KortexSignal<int>>(
      create: (_) => KortexSignal<int>(widget.initialIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KortexScope(
      providers: [_indexProvider],
      child: KortexWatch(
        builder: (context, _) {
          final signal = context.readKortex<KortexSignal<int>>();
          final active = signal.value;
          return Scaffold(
            body: IndexedStack(
              index: active,
              children: widget.destinations
                  .map((destination) => destination.page)
                  .toList(),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: active,
              onDestinationSelected: (index) => signal.value = index,
              destinations: widget.destinations.map((destination) {
                final selectedIcon = destination.selectedIcon;
                return NavigationDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: selectedIcon == null
                      ? null
                      : Icon(selectedIcon),
                  label: destination.label,
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
