import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

void main() {
  group('DoctorCommand', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('kortex_cli_doctor_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('fails when pubspec.yaml is missing', () {
      final code = runKortexCli(['doctor', '--no-color'], tempDir);
      expect(code, KortexExitCodes.ioError);
    });

    test('succeeds when pubspec.yaml has kortex_state', () {
      File('${tempDir.path}/pubspec.yaml').writeAsStringSync(
        'name: sample\ndependencies:\n  kortex_state: ^1.0.0\n',
      );
      final code = runKortexCli(['doctor', '--no-color'], tempDir);
      expect(code, KortexExitCodes.success);
    });
  });
}
