import 'dart:io';

import '../../kortex_cli.dart' show KortexExitCodes;
import '../utils/cli_colors.dart';
import '../utils/cli_command.dart';
import '../utils/cli_options.dart';

/// Validates the current workspace against Kortex project conventions.
class DoctorCommand implements IKortexCliCommand {
  const DoctorCommand();

  @override
  String get name => 'doctor';

  @override
  String get usage => 'Checks Kortex project setup and conventions';

  @override
  void printHelp() {
    stdout.writeln(
      'kortex doctor  Checks Kortex project setup and conventions',
    );
    stdout.writeln('');
    stdout.writeln('Usage:');
    stdout.writeln('  kortex doctor [--no-color]');
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    var hasFailure = false;

    final pubspecFile = File('${workingDirectory.path}/pubspec.yaml');
    if (!pubspecFile.existsSync()) {
      stdout.writeln(
        '${KortexCliColors.red('[FAIL]')} pubspec.yaml not found in ${workingDirectory.path}',
      );
      return KortexExitCodes.ioError;
    }

    final pubspec = pubspecFile.readAsStringSync();
    stdout.writeln('${KortexCliColors.green('[OK]')} pubspec.yaml found');

    if (pubspec.contains('kortex:') || pubspec.contains('kortex_state:')) {
      stdout.writeln(
        '${KortexCliColors.green('[OK]')} kortex / kortex_state dependency present',
      );
    } else {
      hasFailure = true;
      stdout.writeln(
        '${KortexCliColors.red('[FAIL]')} Missing kortex or kortex_state dependency in pubspec.yaml',
      );
    }

    final analysisFile = File('${workingDirectory.path}/analysis_options.yaml');
    if (analysisFile.existsSync() &&
        analysisFile.readAsStringSync().contains('kortex_lint')) {
      stdout.writeln(
        '${KortexCliColors.green('[OK]')} kortex_lint configured in analysis_options.yaml',
      );
    } else {
      stdout.writeln(
        '${KortexCliColors.yellow('[WARN]')} kortex_lint not configured in analysis_options.yaml',
      );
    }

    final appModule = File('${workingDirectory.path}/lib/app/app_module.dart');
    if (appModule.existsSync()) {
      stdout.writeln(
        '${KortexCliColors.green('[OK]')} lib/app/app_module.dart found',
      );
    } else {
      stdout.writeln(
        '${KortexCliColors.yellow('[WARN]')} lib/app/app_module.dart not found',
      );
    }

    return hasFailure ? KortexExitCodes.usageError : KortexExitCodes.success;
  }
}
