import 'dart:io';

import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_path_guard.dart';
import '../templates/app_router_template.dart';
import '../templates/app_routes_template.dart';
import '../templates/app_template.dart';
import '../templates/app_test_template.dart';
import '../templates/home_controller_template.dart';
import '../templates/home_page_template.dart';
import '../templates/main_template.dart';
import '../templates/pubspec_template.dart';

List<(String, String)> appScaffoldFiles(String appName) => <(String, String)>[
  ('pubspec.yaml', pubspecTemplate(appName)),
  ('lib/main.dart', mainTemplate()),
  ('lib/app/app.dart', appTemplate(appName)),
  ('lib/app/routes/app_routes.dart', appRoutesTemplate()),
  ('lib/app/routes/app_router.dart', appRouterTemplate()),
  ('lib/app/home/home_controller.dart', homeControllerTemplate()),
  ('lib/app/home/home_page.dart', homePageTemplate()),
  ('test/widget_test.dart', appTestTemplate(appName)),
];

class CreateAppCommand implements IKortexCliCommand {
  const CreateAppCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'create';

  @override
  String get usage =>
      'kortex create <app_name> [--force]    Cria estrutura base em <app_name>/';

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
  }) {
    if (args.isEmpty) {
      throw const KortexUsageError('Missing <app_name> for "create".');
    }
    final appName = _guard.requireValidName(args.first, field: 'app name');
    final root = Directory(
      '${workingDirectory.path}${Platform.pathSeparator}$appName',
    );
    final files = appScaffoldFiles(appName);
    _guard.requireWritable(
      root,
      files.map((file) => file.$1).toList(),
      force: force,
    );
    for (final (relativePath, content) in files) {
      _writer.writeFile(root, relativePath, content, force: force);
    }
    _writer.ensureDir(root, 'lib/core');
    _writer.ensureDir(root, 'lib/modules');
    stdout.writeln('App "$appName" criado em ${root.path}');
    return KortexExitCodes.success;
  }
}
