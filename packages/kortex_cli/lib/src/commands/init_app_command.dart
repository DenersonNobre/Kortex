import 'dart:io';

import '../templates/pubspec_template.dart';
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import '../utils/cli_process_runner.dart';
import '../utils/naming.dart';
import 'create_app_command.dart';

class InitAppCommand implements IKortexCliCommand {
  const InitAppCommand(
    this._writer, {
    this.processRunner = const SystemCliProcessRunner(),
  });

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;
  final ICliProcessRunner processRunner;

  @override
  String get name => 'init';

  @override
  String get usage =>
      'kortex init [app_name] [opcoes]       Inicializa estrutura Kortex no diretório atual';

  @override
  void printHelp() {
    stdout.writeln('Uso:');
    stdout.writeln(
      '  kortex init [app_name] [opcoes]       Inicializa estrutura Kortex no diretório atual',
    );
    stdout.writeln('');
    stdout.writeln('Opcoes:');
    stdout.writeln(
      '  --force                  Sobrescreve arquivos gerados existentes',
    );
    stdout.writeln(
      '  --dry-run                Exibe os arquivos sem gravar em disco',
    );
    stdout.writeln(
      '  --no-pub                 Pula `flutter pub get` ao final',
    );
    stdout.writeln('');
    stdout.writeln('Exemplos:');
    stdout.writeln('  kortex init');
    stdout.writeln('  kortex init meu_app');
    stdout.writeln('  kortex init --dry-run');
    stdout.writeln('  kortex init meu_app --no-pub');
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    final opts = options ?? KortexCliOptions(positional: args, force: force);
    final effectiveForce = force || opts.force;
    final rawName = args.isEmpty
        ? workingDirectory.uri.pathSegments.where((s) => s.isNotEmpty).last
        : args.first;
    final appName = _guard.requireValidName(
      normalizePackageName(rawName),
      field: 'app name',
    );

    final pubspecFile = File(
      '${workingDirectory.path}${Platform.pathSeparator}pubspec.yaml',
    );
    final hasExistingPubspec = pubspecFile.existsSync();
    final hasAnalysisOptions = File(
      '${workingDirectory.path}${Platform.pathSeparator}analysis_options.yaml',
    ).existsSync();

    final files = appScaffoldFiles(
      appName,
      includePubspec: !hasExistingPubspec || effectiveForce,
      includeAnalysisOptions: !hasAnalysisOptions || effectiveForce,
    );
    _guard.requireWritable(
      workingDirectory,
      files.map((file) => file.$1).toList(),
      force: effectiveForce,
    );

    if (opts.dryRun) {
      printDryRunPlan(workingDirectory, files);
      if (hasExistingPubspec && !effectiveForce) {
        stdout.writeln('  ~ pubspec.yaml (garantir dependencia kortex_lib)');
      }
      return KortexExitCodes.success;
    }

    if (hasExistingPubspec && !effectiveForce) {
      final updatedPubspec = ensureKortexDependencyInPubspec(
        pubspecFile.readAsStringSync(),
      );
      _writer.writeFile(
        workingDirectory,
        'pubspec.yaml',
        updatedPubspec,
        force: true,
      );
    }

    writeAppScaffoldFiles(
      _writer,
      workingDirectory,
      files,
      force: effectiveForce,
    );

    if (opts.runPubGet && hasExistingPubspec) {
      final result = processRunner.run('flutter', const [
        'pub',
        'get',
      ], workingDirectory: workingDirectory.path);
      if (result.exitCode != 0) {
        throw KortexIoError(
          'flutter pub get failed (exit ${result.exitCode}): '
          '${result.stderr}${result.stdout}',
        );
      }
    }

    stdout.writeln('App Kortex inicializado em ${workingDirectory.path}');
    return KortexExitCodes.success;
  }
}
