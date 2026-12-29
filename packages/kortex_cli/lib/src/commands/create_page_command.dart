import 'dart:io';

import '../templates/controller_template.dart';
import '../templates/page_template.dart';
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_messages.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import 'create_app_command.dart' show printDryRunPlan;
import '../utils/naming.dart';

class CreatePageCommand implements IKortexCliCommand {
  const CreatePageCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'page';

  @override
  String get usage => KortexCliMessages.pageUsage;

  @override
  void printHelp() {
    stdout.writeln(KortexCliMessages.usageHeader);
    stdout.writeln('  ${KortexCliMessages.pageUsage}');
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.argumentsHeader);
    stdout.writeln(KortexCliMessages.pageArgModuleName);
    stdout.writeln(KortexCliMessages.pageArgPageName);
    stdout.writeln(KortexCliMessages.pageArgEntity);
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.optionsHeader);
    stdout.writeln(KortexCliMessages.pageOptionForce);
    stdout.writeln('');
    stdout.writeln(KortexCliMessages.examplesHeader);
    stdout.writeln(KortexCliMessages.pageExampleBasic);
    stdout.writeln(KortexCliMessages.pageExampleWithEntity);
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    if (args.length < 2) {
      throw const KortexUsageError(KortexCliMessages.pageMissingArgs);
    }
    final moduleName = _guard.requireValidName(
      args[0],
      field: KortexCliMessages.fieldModuleName,
    );
    final pageName = _guard.requireValidName(
      args[1],
      field: KortexCliMessages.fieldPageName,
    );
    _guard.requireValidName(
      args.length > 2 ? args[2] : toEntityName(pageName),
      field: KortexCliMessages.fieldEntityName,
    );
    final pagePascal = toPascalCase(pageName);

    final base = 'lib/modules/$moduleName';
    final featureBase = '$base/features/$pageName';

    final files = <(String, String)>[
      (
        '$featureBase/${pageName}_controller.dart',
        controllerTemplate(pagePascal),
      ),
      (
        '$featureBase/${pageName}_view.dart',
        pageTemplate(pagePascal, pageName),
      ),
    ];

    _guard.requireWritable(
      workingDirectory,
      files.map((file) => file.$1).toList(),
      force: force,
    );
    if (options?.dryRun ?? false) {
      printDryRunPlan(workingDirectory, files);
      return KortexExitCodes.success;
    }
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }
    stdout.writeln(KortexCliMessages.pageCreated(pageName, featureBase));
    return KortexExitCodes.success;
  }
}
