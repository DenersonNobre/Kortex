import 'dart:io';

import '../templates/feature_controller_template.dart';
import '../templates/feature_usecases_template.dart';
import '../templates/feature_view_template.dart';
import '../templates/usecase_template.dart';
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import '../utils/naming.dart';

class CreateFeatureCommand implements IKortexCliCommand {
  const CreateFeatureCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'feature';

  @override
  String get usage =>
      'kortex feature <module_name> <feature_name> [entity] [--force]  Cria feature em um módulo';

  @override
  void printHelp() {
    stdout.writeln('Uso:');
    stdout.writeln(
      '  kortex feature <module_name> <feature_name> [entity] [--force]  Cria feature em um módulo',
    );
    stdout.writeln('');
    stdout.writeln('Argumentos:');
    stdout.writeln('  module_name              Nome do modulo existente');
    stdout.writeln('  feature_name             Nome da feature (snake_case)');
    stdout.writeln(
      '  entity                   Nome da entidade (opcional; default: singular de module_name)',
    );
    stdout.writeln('');
    stdout.writeln('Opcoes:');
    stdout.writeln(
      '  --force                  Sobrescreve arquivos gerados existentes',
    );
    stdout.writeln('');
    stdout.writeln('Exemplos:');
    stdout.writeln('  kortex feature clientes salvar_cliente');
    stdout.writeln('  kortex feature clientes editar_cliente cliente');
    stdout.writeln('  kortex feature pedidos cancelar_pedido pedido --force');
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    if (args.length < 2) {
      throw const KortexUsageError(
        'Usage: kortex feature <module_name> <feature_name> [entity].',
      );
    }
    final moduleName = _guard.requireValidName(args[0], field: 'module name');
    final featureName = _guard.requireValidName(args[1], field: 'feature name');
    final entityName = _guard.requireValidName(
      args.length > 2 ? args[2] : toEntityName(moduleName),
      field: 'entity name',
    );
    final entityPascal = toPascalCase(entityName);
    final featurePascal = toPascalCase(featureName);
    final featureLabel = toPascalCase(featureName)
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}');
    final base = 'lib/modules/$moduleName';
    final featureBase = '$base/features/$featureName';

    final files = <(String, String)>[
      (
        '$featureBase/${featureName}_controller.dart',
        featureControllerTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
        ),
      ),
      (
        '$featureBase/${featureName}_view.dart',
        featureViewTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
          featureLabel,
        ),
      ),
      (
        '$featureBase/${featureName}_usecases.dart',
        featureUsecasesTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
        ),
      ),
      (
        '$featureBase/usecases/$featureName.dart',
        usecaseTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
        ),
      ),
    ];

    _guard.requireWritable(
      workingDirectory,
      files.map((file) => file.$1).toList(),
      force: force,
    );
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }
    stdout.writeln('Feature "$featureName" criada em $featureBase');
    return KortexExitCodes.success;
  }
}
