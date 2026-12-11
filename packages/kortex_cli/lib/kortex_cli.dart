/// Pure-Dart CLI for scaffolding Kortex apps and modules.
library;

import 'dart:io';

import 'src/utils/cli_command.dart';
import 'src/utils/cli_errors.dart';
import 'src/utils/cli_exit_codes.dart';
import 'src/utils/cli_file_writer.dart';
import 'src/commands/create_app_command.dart';
import 'src/commands/create_feature_command.dart';
import 'src/commands/init_app_command.dart';
import 'src/commands/create_module_command.dart';
import 'src/commands/create_page_command.dart';

export 'src/utils/cli_command.dart' show kortexForceFlag;
export 'src/utils/cli_errors.dart';
export 'src/utils/cli_exit_codes.dart';
export 'src/utils/cli_file_writer.dart';
export 'src/utils/cli_path_guard.dart';

/// Executes the `kortex` CLI with [args] in [workingDirectory].
int runKortexCli(
  List<String> args,
  Directory workingDirectory, {
  ICliFileWriter writer = const DiskCliFileWriter(),
}) {
  final force = args.contains(kortexForceFlag);
  final positional = args.where((arg) => arg != kortexForceFlag).toList();
  final commands = <String, IKortexCliCommand>{
    for (final cmd in [
      CreateAppCommand(writer),
      InitAppCommand(writer),
      CreateModuleCommand(writer),
      CreateFeatureCommand(writer),
      CreatePageCommand(writer),
    ])
      cmd.name: cmd,
  };

  if (positional.isEmpty ||
      positional.first == 'help' ||
      positional.first == '--help') {
    _printUsage(commands.values);
    return KortexExitCodes.success;
  }

  final command = commands[positional.first];
  if (command == null) {
    stderr.writeln('Comando invalido: ${args.join(' ')}');
    _printUsage(commands.values);
    return KortexExitCodes.usageError;
  }

  try {
    return command.execute(
      positional.sublist(1),
      workingDirectory,
      force: force,
    );
  } on KortexUsageError catch (error) {
    stderr.writeln(error.message);
    _printUsage(commands.values);
    return KortexExitCodes.usageError;
  } on IOException catch (error) {
    stderr.writeln('Erro de I/O: $error');
    return KortexExitCodes.ioError;
  }
}

void _printUsage(Iterable<IKortexCliCommand> commands) {
  stdout.writeln('kortex_cli — Scaffolding para apps Kortex');
  stdout.writeln('');
  stdout.writeln('Uso:');
  for (final cmd in commands) {
    stdout.writeln('  ${cmd.usage}');
  }
  stdout.writeln('  kortex help                          Exibe esta ajuda');
  stdout.writeln('');
  stdout.writeln('Use --force para sobrescrever arquivos gerados existentes.');
}
