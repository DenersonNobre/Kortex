import 'dart:io';

import '../templates/feature_controller_template.dart';
import '../templates/feature_usecases_template.dart';
import '../templates/feature_view_template.dart';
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

class CreateFeatureCommand implements IKortexCliCommand {
  const CreateFeatureCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'feature';

  @override
  String get usage => KortexCliMessages.featureUsage;

  @override
  void printHelp() {
    stdout.writeln(KortexCliMessages.usageHeader);
    stdout.writeln('  ${KortexCliMessages.featureUsage}');
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.argumentsHeader);
    stdout.writeln(KortexCliMessages.featureArgModuleName);
    stdout.writeln(KortexCliMessages.featureArgFeatureName);
    stdout.writeln(KortexCliMessages.featureArgEntity);
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.optionsHeader);
    stdout.writeln(KortexCliMessages.featureOptionForce);
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.examplesHeader);
    stdout.writeln(KortexCliMessages.featureExampleBasic);
    stdout.writeln(KortexCliMessages.featureExampleWithEntity);
    stdout.writeln(KortexCliMessages.featureExampleForce);
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    if (args.length < 2) {
      throw const KortexUsageError(KortexCliMessages.featureMissingArgs);
    }
    final moduleName = _guard.requireValidName(
      args[0],
      field: KortexCliMessages.fieldModuleName,
    );
    final featureName = _guard.requireValidName(
      args[1],
      field: KortexCliMessages.fieldFeatureName,
    );
    final entityName = _guard.requireValidName(
      args.length > 2 ? args[2] : toEntityName(moduleName),
      field: KortexCliMessages.fieldEntityName,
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
    if (options?.dryRun ?? false) {
      printDryRunPlan(workingDirectory, files);
      return KortexExitCodes.success;
    }
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }
    stdout.writeln(KortexCliMessages.featureCreated(featureName, featureBase));
    return KortexExitCodes.success;
  }
}
