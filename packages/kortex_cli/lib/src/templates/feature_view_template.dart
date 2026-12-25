String featureViewTemplate(
  String moduleName,
  String entityName,
  String entityPascal,
  String featureName,
  String featurePascal,
  String featureLabel,
) =>
    '''
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

import '../../domain/$entityName.dart';
import '${featureName}_controller.dart';

class ${featurePascal}View extends StatelessWidget {
  const ${featurePascal}View({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.readKortex<${featurePascal}Controller>();
    return Scaffold(
      appBar: AppBar(title: const Text('$featureLabel')),
      body: KortexWatch(
        builder: (context, _) {
          final state = controller.items.state.value;
          return switch (state) {
            KortexAsyncLoading<List<$entityPascal>>() =>
              const Center(child: CircularProgressIndicator()),
            KortexAsyncError<List<$entityPascal>>(:final error) =>
              Center(child: Text('\$error')),
            KortexAsyncData<List<$entityPascal>>(:final value) =>
              ListView.builder(
                itemCount: value.length,
                itemBuilder: (context, index) =>
                    ListTile(title: Text(value[index].nome)),
              ),
          };
        },
      ),
    );
  }
}
''';
