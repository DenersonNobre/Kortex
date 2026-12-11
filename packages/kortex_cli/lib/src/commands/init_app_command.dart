import 'dart:io';

import '../utils/cli_command.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_path_guard.dart';
import '../utils/naming.dart';
import 'create_app_command.dart';

class InitAppCommand implements IKortexCliCommand {
  const InitAppCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'init';

  @override
  String get usage =>
      'kortex init [app_name] [--force]      Inicializa estrutura Kortex no diretório atual (não destrutivo)';

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
  }) {
    final rawName = args.isEmpty
        ? workingDirectory.uri.pathSegments.where((s) => s.isNotEmpty).last
        : args.first;
    final appName = _guard.requireValidName(
      normalizePackageName(rawName),
      field: 'app name',
    );
    final files = appScaffoldFiles(appName);
    _guard.requireWritable(
      workingDirectory,
      files.map((file) => file.$1).toList(),
      force: force,
    );
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }
    _writer.ensureDir(workingDirectory, 'lib/core');
    _writer.ensureDir(workingDirectory, 'lib/modules');
    stdout.writeln('App Kortex inicializado em ${workingDirectory.path}');
    return KortexExitCodes.success;
  }
}
