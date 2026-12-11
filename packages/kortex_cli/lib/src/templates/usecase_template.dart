String usecaseTemplate(
  String moduleName,
  String entityName,
  String entityPascal,
  String featureName,
  String featurePascal,
) =>
    '''
import '../../../domain/$entityName.dart';
import '../../../data/${entityName}_repository.dart';

class ${featurePascal}Usecase {
  const ${featurePascal}Usecase(this._repository);

  final ${entityPascal}Repository _repository;

  Future<List<$entityPascal>> call() => _repository.listar();
}
''';
