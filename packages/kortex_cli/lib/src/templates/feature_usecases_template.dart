String featureUsecasesTemplate(
  String moduleName,
  String entityName,
  String entityPascal,
  String featureName,
  String featurePascal,
) =>
    '''
import '../../domain/$entityName.dart';
import '../../data/${entityName}_repository.dart';
import 'usecases/$featureName.dart';

class ${featurePascal}Usecases {
  ${featurePascal}Usecases(this._repository);

  final ${entityPascal}Repository _repository;

  Future<List<$entityPascal>> listar() => ${featurePascal}Usecase(_repository).call();
}
''';
