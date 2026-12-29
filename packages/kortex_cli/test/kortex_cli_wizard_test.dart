import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

class _FakeProcessRunner implements ICliProcessRunner {
  final calls = <List<String>>[];

  @override
  ProcessResult run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
  }) {
    calls.add([executable, ...arguments]);
    if (arguments.first == 'create') {
      final root = Directory('$workingDirectory/${arguments.last}')
        ..createSync(recursive: true);
      File('${root.path}/analysis_options.yaml').writeAsStringSync('');
    }
    return ProcessResult(0, 0, '', '');
  }
}

void main() {
  test('wizard coleta nome, organizacao e plataformas', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_wizard_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final runner = _FakeProcessRunner();
    final answers = ['sample_app', 'com.example', 'android,web'];
    final prompts = <String>[];

    final result = runKortexCli(
      ['create'],
      dir,
      processRunner: runner,
      promptReader: (prompt) {
        prompts.add(prompt);
        return answers.removeAt(0);
      },
    );

    expect(result, 0);
    expect(prompts, [
      'App name: ',
      'Organization (optional): ',
      'Platforms (optional, comma-separated): ',
    ]);
    expect(runner.calls, [
      [
        'flutter',
        'create',
        '--no-pub',
        '--project-name',
        'sample_app',
        '--platforms',
        'android,web',
        '--org',
        'com.example',
        'sample_app',
      ],
      ['flutter', 'pub', 'get'],
    ]);
    expect(
      File('${dir.path}/sample_app/lib/app/app_module.dart').existsSync(),
      isTrue,
    );
  });

  test('wizard aceita organizacao e plataformas opcionais vazias', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_wizard_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final runner = _FakeProcessRunner();
    final answers = ['sample_app', ' ', ''];

    expect(
      runKortexCli(
        ['create'],
        dir,
        processRunner: runner,
        promptReader: (_) => answers.removeAt(0),
      ),
      0,
    );
    expect(runner.calls.first, [
      'flutter',
      'create',
      '--no-pub',
      '--project-name',
      'sample_app',
      'sample_app',
    ]);
  });

  test('wizard interrompe quando o nome nao e informado', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_wizard_');
    addTearDown(() => dir.deleteSync(recursive: true));
    var promptCount = 0;

    expect(
      runKortexCli(
        ['create'],
        dir,
        promptReader: (_) {
          promptCount++;
          return null;
        },
      ),
      KortexExitCodes.usageError,
    );
    expect(promptCount, 1);
    expect(dir.listSync(), isEmpty);
  });

  test('nome explicito nao inicia prompts interativos', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_wizard_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final runner = _FakeProcessRunner();
    var promptCount = 0;

    expect(
      runKortexCli(
        ['create', 'explicit_app', '--no-flutter-create', '--no-pub'],
        dir,
        processRunner: runner,
        promptReader: (_) {
          promptCount++;
          return null;
        },
      ),
      0,
    );
    expect(promptCount, 0);
    expect(Directory('${dir.path}/explicit_app').existsSync(), isTrue);
  });
}
