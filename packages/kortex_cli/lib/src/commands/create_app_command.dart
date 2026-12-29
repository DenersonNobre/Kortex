import 'dart:io';

import '../templates/analysis_options_template.dart';
import '../templates/app_module_template.dart';
import '../templates/app_router_template.dart';
import '../templates/app_routes_template.dart';
import '../templates/app_shell_template.dart';
import '../templates/app_test_template.dart';
import '../templates/core_template.dart';
import '../templates/home_context_template.dart';
import '../templates/home_controller_template.dart';
import '../templates/home_page_template.dart';
import '../templates/main_template.dart';
import '../templates/pubspec_template.dart';
import '../templates/readme_template.dart';
import '../templates/themes_template.dart';
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import '../utils/cli_process_runner.dart';

List<(String, String)> appScaffoldFiles(
  String appName, {
  bool includePubspec = true,
  bool includeAnalysisOptions = true,
}) => <(String, String)>[
  if (includePubspec) ('pubspec.yaml', pubspecTemplate(appName)),
  if (includeAnalysisOptions)
    ('analysis_options.yaml', analysisOptionsTemplate()),
  ('README.md', readmeTemplate(appName)),
  ('lib/main.dart', mainTemplate()),
  ('lib/app/app_module.dart', appModuleTemplate()),
  ('lib/app/app_shell.dart', appShellTemplate(appName)),
  ('lib/app/routes/app_routes.dart', appRoutesTemplate()),
  ('lib/app/routes/app_router.dart', appRouterTemplate()),
  ('lib/app/themes/app_theme.dart', appThemeTemplate()),
  ('lib/core/core.dart', coreTemplate()),
  ('lib/core/types/types.dart', coreTypesTemplate()),
  ('lib/core/ui/error_feedback_mixin.dart', coreErrorFeedbackMixinTemplate()),
  (
    'lib/core/ui/error_snackbar_listener.dart',
    coreErrorSnackbarListenerTemplate(),
  ),
  ('lib/core/session/session.dart', coreSessionTemplate()),
  ('lib/core/session/session_provider.dart', coreSessionProviderTemplate()),
  ('lib/core/session/session_failures.dart', coreSessionFailuresTemplate()),
  ('lib/modules/home/home_context.dart', homeContextTemplate(appName)),
  (
    'lib/modules/home/features/counter/home_controller.dart',
    homeControllerTemplate(),
  ),
  ('lib/modules/home/features/counter/home_page.dart', homePageTemplate()),
  ('test/widget_test.dart', appTestTemplate(appName)),
];

void writeAppScaffoldFiles(
  ICliFileWriter writer,
  Directory root,
  List<(String, String)> files, {
  required bool force,
}) {
  for (final (relativePath, content) in files) {
    writer.writeFile(root, relativePath, content, force: force);
  }
}

void printDryRunPlan(Directory root, List<(String, String)> files) {
  stdout.writeln('[dry-run] Alvo: ${root.path}');
  for (final (relativePath, _) in files) {
    stdout.writeln('  + $relativePath');
  }
}

class CreateAppCommand implements IKortexCliCommand {
  const CreateAppCommand(
    this._writer, {
    this.processRunner = const SystemCliProcessRunner(),
  });

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;
  final ICliProcessRunner processRunner;

  @override
  String get name => 'create';

  @override
  String get usage =>
      'kortex create <app_name> [opcoes]     Cria projeto Flutter + estrutura Kortex';

  @override
  void printHelp() {
    stdout.writeln('Uso:');
    stdout.writeln(
      '  kortex create <app_name> [opcoes]     Cria projeto Flutter + estrutura Kortex',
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
      '  --platforms=<lista>      Plataformas passadas ao `flutter create`',
    );
    stdout.writeln(
      '  --org=<org>              Organizacao passada ao `flutter create`',
    );
    stdout.writeln(
      '  --no-flutter-create      Pula `flutter create`',
    );
    stdout.writeln('  --no-pub                 Pula `flutter pub get` ao final');
    stdout.writeln('');
    stdout.writeln('Exemplos:');
    stdout.writeln('  kortex create meu_app');
    stdout.writeln(
      '  kortex create meu_app --platforms=android,ios --org=com.exemplo',
    );
    stdout.writeln('  kortex create meu_app --dry-run');
    stdout.writeln('  kortex create meu_app --no-flutter-create --no-pub');
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    if (args.isEmpty) {
      throw const KortexUsageError('Missing <app_name> for "create".');
    }
    final opts = options ?? KortexCliOptions(positional: args, force: force);
    final effectiveForce = force || opts.force;
    final appName = _guard.requireValidName(args.first, field: 'app name');
    final root = Directory(
      '${workingDirectory.path}${Platform.pathSeparator}$appName',
    );

    if (opts.runFlutterCreate) {
      return _createWithFlutter(
        appName,
        root,
        workingDirectory,
        opts,
        force: effectiveForce,
      );
    }

    final files = appScaffoldFiles(appName);
    _guard.requireWritable(
      root,
      files.map((file) => file.$1).toList(),
      force: effectiveForce,
    );
    if (opts.dryRun) {
      printDryRunPlan(root, files);
      return KortexExitCodes.success;
    }

    writeAppScaffoldFiles(_writer, root, files, force: effectiveForce);
    if (opts.runPubGet) {
      _runFlutterPubGet(root);
    }
    stdout.writeln('App "$appName" criado em ${root.path}');
    return KortexExitCodes.success;
  }

  int _createWithFlutter(
    String appName,
    Directory root,
    Directory workingDirectory,
    KortexCliOptions opts, {
    required bool force,
  }) {
    if (root.existsSync() && root.listSync().isNotEmpty && !force) {
      throw KortexIoError(
        'Directory already exists and is not empty: $appName (use --force to overwrite).',
      );
    }

    final files = appScaffoldFiles(appName, includeAnalysisOptions: false);
    if (opts.dryRun) {
      stdout.writeln('[dry-run] Executaria: flutter create --no-pub $appName');
      printDryRunPlan(root, files);
      return KortexExitCodes.success;
    }

    final flutterArgs = <String>[
      'create',
      '--no-pub',
      '--project-name',
      appName,
      if (opts.platforms != null) ...['--platforms', opts.platforms!],
      if (opts.org != null) ...['--org', opts.org!],
      appName,
    ];
    final createResult = processRunner.run(
      'flutter',
      flutterArgs,
      workingDirectory: workingDirectory.path,
    );
    if (createResult.exitCode != 0) {
      throw KortexIoError(
        'flutter create failed (exit ${createResult.exitCode}): '
        '${createResult.stderr}${createResult.stdout}',
      );
    }

    final overlayFiles = appScaffoldFiles(appName);
    writeAppScaffoldFiles(_writer, root, overlayFiles, force: true);

    if (opts.runPubGet) {
      _runFlutterPubGet(root);
    }
    stdout.writeln('App "$appName" criado em ${root.path}');
    return KortexExitCodes.success;
  }

  void _runFlutterPubGet(Directory root) {
    final result = processRunner.run('flutter', const [
      'pub',
      'get',
    ], workingDirectory: root.path);
    if (result.exitCode != 0) {
      throw KortexIoError(
        'flutter pub get failed (exit ${result.exitCode}): '
        '${result.stderr}${result.stdout}',
      );
    }
  }
}
