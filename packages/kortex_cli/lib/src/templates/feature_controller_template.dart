String featureControllerTemplate(
  String moduleName,
  String entityName,
  String entityPascal,
  String featureName,
  String featurePascal,
) =>
    '''
import 'package:kortex_state/kortex_state.dart';

import '../../domain/$entityName.dart';
import '${featureName}_usecases.dart';

class ${featurePascal}Controller extends IKortexController {
  ${featurePascal}Controller(this._usecases) {
    autoDispose(items);
  }

  final ${featurePascal}Usecases _usecases;

  late final items = KortexResource<List<$entityPascal>>(
    () => _usecases.listar(),
  );
}
''';
