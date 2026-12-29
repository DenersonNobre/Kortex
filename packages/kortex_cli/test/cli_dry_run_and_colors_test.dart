import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:kortex_cli/src/utils/cli_colors.dart';
import 'package:test/test.dart';

void main() {
  group('--dry-run across module, feature, and page', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kortex_cli_dry_run_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
      KortexCliColors.noColorFlag = false;
    });

    test('module --dry-run does not write files to disk', () {
      final exitCode = runKortexCli(['module', 'orders', '--dry-run'], tempDir);
      expect(exitCode, KortexExitCodes.success);
      expect(
        Directory('${tempDir.path}/lib/modules/orders').existsSync(),
        isFalse,
      );
    });

    test('feature --dry-run does not write files to disk', () {
      final exitCode = runKortexCli([
        'feature',
        'orders',
        'cancel_order',
        '--dry-run',
      ], tempDir);
      expect(exitCode, KortexExitCodes.success);
      expect(
        Directory('${tempDir.path}/lib/modules/orders/features/cancel_order')
            .existsSync(),
        isFalse,
      );
    });

    test('page --dry-run does not write files to disk', () {
      final exitCode = runKortexCli([
        'page',
        'orders',
        'order_detail',
        '--dry-run',
      ], tempDir);
      expect(exitCode, KortexExitCodes.success);
      expect(
        Directory('${tempDir.path}/lib/modules/orders/features/order_detail')
            .existsSync(),
        isFalse,
      );
    });
  });

  group('KortexCliColors', () {
    test('returns plain text when --no-color is enabled', () {
      KortexCliColors.noColorFlag = true;
      expect(KortexCliColors.green('ok'), 'ok');
      expect(KortexCliColors.red('err'), 'err');
      expect(KortexCliColors.bold('title'), 'title');
    });
  });
}
