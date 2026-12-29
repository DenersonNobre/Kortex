import 'dart:io';

import '../../kortex_cli.dart' show KortexExitCodes;
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_file_writer.dart';
import '../utils/naming.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import 'create_app_command.dart' show printDryRunPlan;

/// Generates a service interface and implementation inside a module.
class CreateServiceCommand implements IKortexCliCommand {
  const CreateServiceCommand(this._writer);

  final ICliFileWriter _writer;
  static const KortexPathGuard _guard = KortexPathGuard();

  @override
  String get name => 'service';

  @override
  String get usage => 'Creates a service inside lib/modules/<module>/data/';

  @override
  void printHelp() {
    stdout.writeln(
      'kortex service <module_name> <service_name> [--force] [--dry-run]',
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
        'Usage: kortex service <module_name> <service_name>',
      );
    }
    final moduleName = _guard.requireValidName(args[0], field: 'module name');
    final serviceName = _guard.requireValidName(args[1], field: 'service name');
    final servicePascal = toPascalCase(serviceName);
    final path = 'lib/modules/$moduleName/data/${serviceName}_service.dart';
    final content =
        '''
/// Service contract for $servicePascal.
abstract interface class I${servicePascal}Service {}

/// Default implementation of [I${servicePascal}Service].
class ${servicePascal}Service implements I${servicePascal}Service {
  const ${servicePascal}Service();
}
''';
    final files = [(path, content)];
    _guard.requireWritable(workingDirectory, [path], force: force);
    if (options?.dryRun ?? false) {
      printDryRunPlan(workingDirectory, files);
      return KortexExitCodes.success;
    }
    _writer.writeFile(workingDirectory, path, content, force: force);
    stdout.writeln('Service "$serviceName" created at $path');
    return KortexExitCodes.success;
  }
}
