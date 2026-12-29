import 'dart:io';

import '../../kortex_cli.dart' show KortexExitCodes;
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_file_writer.dart';
import '../utils/naming.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import 'create_app_command.dart' show printDryRunPlan;

/// Generates a repository interface and implementation inside a module.
class CreateRepositoryCommand implements IKortexCliCommand {
  const CreateRepositoryCommand(this._writer);

  final ICliFileWriter _writer;
  static const KortexPathGuard _guard = KortexPathGuard();

  @override
  String get name => 'repository';

  @override
  String get usage => 'Creates a repository inside lib/modules/<module>/data/';

  @override
  void printHelp() {
    stdout.writeln(
      'kortex repository <module_name> <repository_name> [--force] [--dry-run]',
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
    if (args.length < 2) {
      throw KortexUsageError(
        'Usage: kortex repository <module_name> <repository_name>',
      );
    }
    final moduleName = _guard.requireValidName(args[0], field: 'module name');
    final repoName = _guard.requireValidName(args[1], field: 'repository name');
    final repoPascal = toPascalCase(repoName);
    final path = 'lib/modules/$moduleName/data/${repoName}_repository.dart';
    final content =
        '''
/// Repository contract for $repoPascal.
abstract interface class I${repoPascal}Repository {}

/// Default implementation of [I${repoPascal}Repository].
class ${repoPascal}Repository implements I${repoPascal}Repository {
  const ${repoPascal}Repository();
}
''';
    final files = [(path, content)];
    _guard.requireWritable(workingDirectory, [path], force: force);
    if (options?.dryRun ?? false) {
      printDryRunPlan(workingDirectory, files);
      return KortexExitCodes.success;
    }
    _writer.writeFile(workingDirectory, path, content, force: force);
    stdout.writeln('Repository "$repoName" created at $path');
    return KortexExitCodes.success;
  }
}
