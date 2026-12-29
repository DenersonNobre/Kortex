import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

void main() {
  const allCommands = [
    'create',
    'init',
    'module',
    'feature',
    'page',
    'service',
    'repository',
    'usecase',
    'doctor',
  ];

  group('Help for all commands', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kortex_cli_help_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    for (final cmd in allCommands) {
      test('kortex help $cmd returns success', () {
        expect(runKortexCli(['help', cmd], tempDir), KortexExitCodes.success);
      });

      test('kortex $cmd --help returns success', () {
        expect(runKortexCli([cmd, '--help'], tempDir), KortexExitCodes.success);
      });
    }
  });

  group('New generators --dry-run', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kortex_cli_gen_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('service, repository, and usecase support --dry-run', () {
      expect(
        runKortexCli(['service', 'orders', 'payment', '--dry-run'], tempDir),
        KortexExitCodes.success,
      );
      expect(
        runKortexCli(['repository', 'orders', 'order', '--dry-run'], tempDir),
        KortexExitCodes.success,
      );
      expect(
        runKortexCli([
          'usecase',
          'orders',
          'checkout',
          'pay_order',
          '--dry-run',
        ], tempDir),
        KortexExitCodes.success,
      );
      expect(Directory('${tempDir.path}/lib').existsSync(), isFalse);
    });
  });
}
