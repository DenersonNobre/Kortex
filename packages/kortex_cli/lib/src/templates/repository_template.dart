String repositoryTemplate(
  String moduleName,
  String entityName,
  String entityPascal,
) =>
    '''
import '../domain/$entityName.dart';

class ${entityPascal}Repository {
  const ${entityPascal}Repository();

  Future<List<$entityPascal>> listar() async {
    return const [];
  }
}
''';
