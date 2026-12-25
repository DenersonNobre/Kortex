String homePageTemplate() => r'''
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

import 'home_controller.dart';

/// Default Flutter counter page, reading [HomeController] from the ancestor [HomeContext] scope.
class HomePage extends IKortexPage<HomeController> {
  const HomePage({
    super.key,
    this.title = 'Home',
    this.onToggleTheme,
  });

  final String title;
  final void Function(Brightness brightness)? onToggleTheme;

  @override
  bool get autoWatch => false;

  @override
  Widget buildPage(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final toggleTheme = onToggleTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
        actions: [
          if (toggleTheme != null)
            IconButton(
              onPressed: () => toggleTheme(brightness),
              tooltip: 'Toggle theme',
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            // Only this Text rebuilds when `controller.counter` changes.
            KortexWatch(
              builder: (context, _) => Text(
                '${controller.counter.value}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.increment,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
''';
