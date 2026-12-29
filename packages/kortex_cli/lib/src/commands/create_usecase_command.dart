import 'dart:io';

import '../../kortex_cli.dart' show KortexExitCodes;
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_file_writer.dart';
import '../utils/naming.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import 'create_app_command.dart' show printDryRunPlan;

/// Generates a usecase inside a module feature.
class CreateUsecaseCommand implements IKortexCliCommand {
  const CreateUsecaseCommand(this._writer);

  final ICliFileWriter _writer;
  static const KortexPathGuard _guard = KortexPathGuard();

  @override
  String get name => 'usecase';

  @override
  String get usage =>
      'Creates a usecase inside lib/modules/<module>/features/<feature>/usecases/';

  @override
  void printHelp() {
    stdout.writeln(
      'kortex usecase <module_name> <feature_name> <usecase_name> [--force] [--dry-run]',
    );
    stdout.writeln('');
    stdout.writeln(usage);
    stdout.writeln('');
    stdout.writeln('Options:');
    stdout.writeln('  --force                  Overwrites existing files');
    stdout.writeln(
      '  --dry-run                Shows the files without writing to disk',
    );
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    if (args.length < 3) {
      throw KortexUsageError(
        'Usage: kortex usecase <module_name> <feature_name> <usecase_name>',
      );
    }
    final moduleName = _guard.requireValidName(args[0], field: 'module name');
    final featureName = _guard.requireValidName(args[1], field: 'feature name');
    final usecaseName = _guard.requireValidName(args[2], field: 'usecase name');
    final usecasePascal = toPascalCase(usecaseName);
    final path =
        'lib/modules/$moduleName/features/$featureName/usecases/$usecaseName.dart';
    final content =
        '''
/// Usecase for $usecasePascal.
class ${usecasePascal}UseCase {
  const ${usecasePascal}UseCase();

  Future<void> call() async {}
}
''';
    final files = [(path, content)];
    _guard.requireWritable(workingDirectory, [path], force: force);
    if (options?.dryRun ?? false) {
      printDryRunPlan(workingDirectory, files);
      return KortexExitCodes.success;
    }
    _writer.writeFile(workingDirectory, path, content, force: force);
    stdout.writeln('Usecase "$usecaseName" created at $path');
    return KortexExitCodes.success;
  }
}
