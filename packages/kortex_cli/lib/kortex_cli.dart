/// Pure-Dart CLI for scaffolding Kortex apps and modules.
library;

import 'dart:io';

import 'src/commands/create_app_command.dart';
import 'src/commands/create_feature_command.dart';
import 'src/commands/create_module_command.dart';
import 'src/commands/create_page_command.dart';
import 'src/commands/create_repository_command.dart';
import 'src/commands/create_service_command.dart';
import 'src/commands/create_usecase_command.dart';
import 'src/commands/doctor_command.dart';
import 'src/commands/init_app_command.dart';
import 'src/utils/cli_command.dart';
import 'src/utils/cli_errors.dart';
import 'src/utils/cli_exit_codes.dart';
import 'src/utils/cli_file_writer.dart';
import 'src/utils/cli_messages.dart';
import 'src/utils/cli_options.dart';
import 'src/utils/cli_process_runner.dart';
import 'src/utils/cli_prompt.dart';

export 'src/utils/cli_command.dart' show kortexForceFlag;
export 'src/utils/cli_errors.dart';
export 'src/utils/cli_exit_codes.dart';
export 'src/utils/cli_file_writer.dart';
export 'src/utils/cli_options.dart';
export 'src/utils/cli_path_guard.dart';
export 'src/utils/cli_process_runner.dart';
export 'src/utils/cli_prompt.dart';

/// Current `kortex_cli` package version.
///
/// Keep in sync with `packages/kortex_cli/pubspec.yaml`.
const String kortexCliVersion = '0.2.1';

/// Executes the `kortex` CLI with [args] in [workingDirectory].
int runKortexCli(
  List<String> args,
  Directory workingDirectory, {
  ICliFileWriter writer = const DiskCliFileWriter(),
  ICliProcessRunner processRunner = const SystemCliProcessRunner(),
  CliPromptReader promptReader = terminalCliPromptReader,
}) {
  final commands = <String, IKortexCliCommand>{
    for (final cmd in [
      CreateAppCommand(
        writer,
        processRunner: processRunner,
        promptReader: promptReader,
      ),
      InitAppCommand(writer, processRunner: processRunner),
      CreateModuleCommand(writer),
      CreateFeatureCommand(writer),
      CreatePageCommand(writer),
      CreateServiceCommand(writer),
      CreateRepositoryCommand(writer),
      CreateUsecaseCommand(writer),
      const DoctorCommand(),
    ])
      cmd.name: cmd,
  };

  final KortexCliOptions options;
  try {
    options = parseKortexCliArgs(args);
  } on KortexUsageError catch (error) {
    stderr.writeln(error.message);
    _printUsage(commands.values);
    return KortexExitCodes.usageError;
  }

  final positional = options.positional;
  if (positional.isEmpty) {
    _printUsage(commands.values);
    return KortexExitCodes.success;
  }

  final first = positional.first;
  if (_isVersionToken(first)) {
    stdout.writeln(KortexCliMessages.versionLine(kortexCliVersion));
    return KortexExitCodes.success;
  }

  if (_isHelpToken(first)) {
    if (positional.length == 1) {
      _printUsage(commands.values);
      return KortexExitCodes.success;
    }
    final target = positional[1];
    if (_isHelpToken(target)) {
      _printUsage(commands.values);
      return KortexExitCodes.success;
    }
    final targetCommand = commands[target];
    if (targetCommand == null) {
      stderr.writeln(KortexCliMessages.invalidHelpCommand(target));
      _printUsage(commands.values);
      return KortexExitCodes.usageError;
    }
    targetCommand.printHelp();
    return KortexExitCodes.success;
  }

  final command = commands[first];
  if (command == null) {
    stderr.writeln(KortexCliMessages.invalidCommand(args.join(' ')));
    _printUsage(commands.values);
    return KortexExitCodes.usageError;
  }

  if (positional.skip(1).any(_isHelpToken)) {
    command.printHelp();
    return KortexExitCodes.success;
  }

  try {
    return command.execute(
      positional.sublist(1),
      workingDirectory,
      force: options.force,
      options: options,
    );
  } on KortexUsageError catch (error) {
    stderr.writeln(error.message);
    stderr.writeln('');
    stderr.writeln(KortexCliMessages.helpHint(command.name));
    return KortexExitCodes.usageError;
  } on IOException catch (error) {
    stderr.writeln(KortexCliMessages.ioError('$error'));
    return KortexExitCodes.ioError;
  }
}

bool _isHelpToken(String token) =>
    token == 'help' || token == '--help' || token == '-h';

bool _isVersionToken(String token) => token == '--version' || token == '-v';

void _printUsage(Iterable<IKortexCliCommand> commands) {
  stdout.writeln(KortexCliMessages.cliDescription);
  stdout.writeln('');
  stdout.writeln(KortexCliMessages.usageHeader);
  for (final cmd in commands) {
    stdout.writeln('  ${cmd.usage}');
  }
  stdout.writeln(KortexCliMessages.usageHelpLine);
  stdout.writeln(KortexCliMessages.usageVersionLine);
  stdout.writeln('');
  stdout.writeln(KortexCliMessages.optionsHeader);
  stdout.writeln(KortexCliMessages.optionForce);
  stdout.writeln(KortexCliMessages.optionDryRun);
  stdout.writeln(KortexCliMessages.optionPlatforms);
  stdout.writeln(KortexCliMessages.optionOrg);
  stdout.writeln(KortexCliMessages.optionNoFlutterCreate);
  stdout.writeln(KortexCliMessages.optionNoPub);
}
