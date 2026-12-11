String homePageTemplate() => r'''
import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import 'home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return KortexScope(
      providers: [
        KortexProvider<HomeController>(create: (scope) => HomeController()),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(title),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('You have pushed the button this many times:'),
              KortexWatch(
                builder: (context, _) {
                  final controller = context.readKortex<HomeController>();
                  return Text(
                    '${controller.counter.value}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  );
                },
              ),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) {
            final controller = context.readKortex<HomeController>();
            return FloatingActionButton(
              onPressed: controller.increment,
              tooltip: 'Increment',
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }
}
''';
