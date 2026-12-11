import 'dart:io';

import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_path_guard.dart';
import '../templates/controller_template.dart';
import '../utils/naming.dart';
import '../templates/page_template.dart';

class CreatePageCommand implements IKortexCliCommand {
  const CreatePageCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'page';

  @override
  String get usage =>
      'kortex page <module_name> <page> [--force] Cria page + controller em lib/modules/<module_name>/ui/';

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
  }) {
    if (args.length < 2) {
      throw const KortexUsageError('Usage: kortex page <module_name> <page>.');
    }
    final moduleName = _guard.requireValidName(args[0], field: 'module name');
    final pageName = _guard.requireValidName(args[1], field: 'page name');
    final pascal = toPascalCase(pageName);
    final base = 'lib/modules/$moduleName/ui';
    final files = <(String, String)>[
      ('$base/${pageName}_controller.dart', controllerTemplate(pascal)),
      ('$base/${pageName}_page.dart', pageTemplate(pascal, pageName)),
    ];
    _guard.requireWritable(
      workingDirectory,
      files.map((file) => file.$1).toList(),
      force: force,
    );
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }
    stdout.writeln('Page "$pageName" criada em $base');
    return KortexExitCodes.success;
  }
}
