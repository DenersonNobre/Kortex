String pageTemplate(String pascal, String name) =>
    '''
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

import '${name}_controller.dart';

class ${pascal}Page extends StatelessWidget {
  const ${pascal}Page({super.key});

  @override
  Widget build(BuildContext context) {
    return KortexScope(
      providers: [
        KortexProvider<${pascal}Controller>(create: (scope) => ${pascal}Controller()),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('$pascal')),
        body: Center(
          child: KortexWatch(
            builder: (context, _) {
              final controller = context.readKortex<${pascal}Controller>();
              return Text('Count: \${controller.count.value}');
            },
          ),
        ),
      ),
    );
  }
}
''';
