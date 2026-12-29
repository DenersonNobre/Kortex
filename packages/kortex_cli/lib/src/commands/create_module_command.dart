import 'dart:io';

import '../templates/entity_template.dart';
import '../templates/feature_controller_template.dart';
import '../templates/feature_usecases_template.dart';
import '../templates/feature_view_template.dart';
import '../templates/module_context_template.dart';
import '../templates/repository_template.dart';
import '../templates/usecase_template.dart';
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_messages.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import 'create_app_command.dart' show printDryRunPlan;
import '../utils/naming.dart';

class CreateModuleCommand implements IKortexCliCommand {
  const CreateModuleCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'module';

  @override
  String get usage => KortexCliMessages.moduleUsage;

  @override
  void printHelp() {
    stdout.writeln(KortexCliMessages.usageHeader);
    stdout.writeln('  ${KortexCliMessages.moduleUsage}');
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.argumentsHeader);
    stdout.writeln(KortexCliMessages.moduleArgModuleName);
    stdout.writeln(KortexCliMessages.moduleArgEntity);
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.optionsHeader);
    stdout.writeln(KortexCliMessages.moduleOptionForce);
    stdout.writeln(KortexCliMessages.moduleOptionNoWire);
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.examplesHeader);
    stdout.writeln(KortexCliMessages.moduleExampleBasic);
    stdout.writeln(KortexCliMessages.moduleExampleWithEntity);
    stdout.writeln(KortexCliMessages.moduleExampleForce);
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    if (args.isEmpty) {
      throw const KortexUsageError(KortexCliMessages.moduleMissingArgs);
    }
    final moduleName = _guard.requireValidName(
      args[0],
      field: KortexCliMessages.fieldModuleName,
    );
    final entityName = _guard.requireValidName(
      args.length > 1 ? args[1] : toEntityName(moduleName),
      field: KortexCliMessages.fieldEntityName,
    );
    final modulePascal = toPascalCase(moduleName);
    final entityPascal = toPascalCase(entityName);
    final featureName = 'listar_$moduleName';
    final featurePascal = toPascalCase(featureName);
    final featureLabel = 'Listar $modulePascal';
    final base = 'lib/modules/$moduleName';
    final featureBase = '$base/features/$featureName';

    final files = <(String, String)>[
      (
        '$base/${moduleName}_context.dart',
        moduleContextTemplate(
          moduleName: moduleName,
          modulePascal: modulePascal,
          entityName: entityName,
          entityPascal: entityPascal,
          featureName: featureName,
          featurePascal: featurePascal,
        ),
      ),
      ('$base/domain/$entityName.dart', entityTemplate(entityPascal)),
      (
        '$base/data/${entityName}_repository.dart',
        repositoryTemplate(moduleName, entityName, entityPascal),
      ),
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
    if (options?.dryRun ?? false) {
      printDryRunPlan(workingDirectory, files);
      return KortexExitCodes.success;
    }
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }

    if (options?.wireModule ?? true) {
      _wireModuleInAppModule(
        workingDirectory,
        moduleName: moduleName,
        modulePascal: modulePascal,
      );
    }

    stdout.writeln(KortexCliMessages.moduleCreated(moduleName, base));
    return KortexExitCodes.success;
  }

  void _wireModuleInAppModule(
    Directory workingDirectory, {
    required String moduleName,
    required String modulePascal,
  }) {
    final sep = Platform.pathSeparator;
    final appModuleFile = File(
      '${workingDirectory.path}${sep}lib${sep}app${sep}app_module.dart',
    );
    if (!appModuleFile.existsSync()) return;

    var content = appModuleFile.readAsStringSync();
    final importLine =
        "import '../modules/$moduleName/${moduleName}_context.dart';";
    if (!content.contains(importLine)) {
      final homeImport = "import '../modules/home/home_context.dart';";
      if (content.contains(homeImport)) {
        content = content.replaceFirst(homeImport, '$homeImport\n$importLine');
      } else {
        content = '$importLine\n$content';
      }
    }

    final moduleInstance = 'const ${modulePascal}Module()';
    if (!content.contains('${modulePascal}Module(')) {
      final modulesRegex = RegExp(
        r'(List<IKortexModule>\s+get\s+modules\s*=>\s*\[)([^\]]*)(\];)',
      );
      content = content.replaceFirstMapped(modulesRegex, (match) {
        final prefix = match.group(1)!;
        final body = match.group(2)!.trim();
        final suffix = match.group(3)!;
        if (body.isEmpty) {
          return '$prefix$moduleInstance$suffix';
        }
        final separator = body.endsWith(',') ? ' ' : ', ';
        return '$prefix$body$separator$moduleInstance$suffix';
      });
    }

    appModuleFile.writeAsStringSync(content);
  }
}
