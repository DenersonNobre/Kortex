String moduleContextTemplate({
  required String moduleName,
  required String modulePascal,
  required String entityName,
  required String entityPascal,
  required String featureName,
  required String featurePascal,
}) =>
    '''
import 'package:flutter/widgets.dart';
import 'package:kortex/kortex.dart' as k;

import 'data/${entityName}_repository.dart';
import 'features/$featureName/${featureName}_controller.dart';
import 'features/$featureName/${featureName}_usecases.dart';
import 'features/$featureName/${featureName}_view.dart';

class ${modulePascal}Module extends k.IKortexModule {
  const ${modulePascal}Module();
}

abstract final class ${modulePascal}Context {
  static Widget ${_lowerFirst(featurePascal)}() {
    final repository = const ${entityPascal}Repository();
    final usecases = ${featurePascal}Usecases(repository);
    return k.KortexScope(
      providers: [
        k.KortexProvider<${featurePascal}Controller>(
          create: (scope) => ${featurePascal}Controller(usecases),
        ),
      ],
      child: const ${featurePascal}View(),
    );
  }
}
''';

String _lowerFirst(String value) =>
    value.isEmpty ? value : '${value[0].toLowerCase()}${value.substring(1)}';
