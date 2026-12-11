import 'dart:io';

import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_path_guard.dart';
import '../templates/controller_template.dart';
import '../templates/controller_test_template.dart';
import '../templates/module_routes_template.dart';
import '../utils/naming.dart';
import '../templates/page_template.dart';

class CreateModuleCommand implements IKortexCliCommand {
  const CreateModuleCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'module';

  @override
  String get usage =>
      'kortex module <module_name> [--force] Cria fatia vertical em lib/modules/<module_name>/';

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
  }) {
    if (args.isEmpty) {
      throw const KortexUsageError('Missing <module_name> for "module".');
    }
    final moduleName = _guard.requireValidName(
      args.first,
      field: 'module name',
    );
    final pascal = toPascalCase(moduleName);
    final base = 'lib/modules/$moduleName';
    final files = <(String, String)>[
      ('$base/ui/${moduleName}_controller.dart', controllerTemplate(pascal)),
      ('$base/ui/${moduleName}_page.dart', pageTemplate(pascal, moduleName)),
      (
        '$base/ui/${moduleName}_routes.dart',
        moduleRoutesTemplate(pascal, moduleName),
      ),
      (
        'test/modules/$moduleName/${moduleName}_controller_test.dart',
        controllerTestTemplate(pascal, moduleName),
      ),
    ];
    _guard.requireWritable(
      workingDirectory,
      files.map((file) => file.$1).toList(),
      force: force,
    );
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }
    for (final sub in ['domain', 'data', 'features']) {
      _writer.ensureDir(workingDirectory, '$base/$sub');
    }
    stdout.writeln('Modulo "$moduleName" criado em $base');
    return KortexExitCodes.success;
  }
}
