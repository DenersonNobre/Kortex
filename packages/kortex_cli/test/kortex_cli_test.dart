import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

class _RecordedCall {
  _RecordedCall(this.executable, this.arguments, this.workingDirectory);

  final String executable;
  final List<String> arguments;
  final String? workingDirectory;
}

class _FakeProcessRunner implements ICliProcessRunner {
  final List<_RecordedCall> calls = [];

  @override
  ProcessResult run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
  }) {
    calls.add(_RecordedCall(executable, arguments, workingDirectory));
    if (executable == 'flutter' &&
        arguments.isNotEmpty &&
        arguments.first == 'create' &&
        workingDirectory != null) {
      final appName = arguments.last;
      final appDir = Directory(
        '$workingDirectory${Platform.pathSeparator}$appName',
      );
      appDir.createSync(recursive: true);
      File('${appDir.path}${Platform.pathSeparator}analysis_options.yaml')
          .writeAsStringSync('include: package:flutter_lints/flutter.yaml\n');
    }
    return ProcessResult(0, 0, '', '');
  }
}

void main() {
  test('kortex help retorna 0', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_help_');
    addTearDown(() => dir.deleteSync(recursive: true));
    expect(runKortexCli(['help'], dir), 0);
  });

  test('kortex create gera estrutura canonica (--no-flutter-create --no-pub)', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_app_');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(
      runKortexCli([
        'create',
        'meu_app',
        '--no-flutter-create',
        '--no-pub',
      ], dir),
      0,
    );
    expect(
      File('${dir.path}/meu_app/analysis_options.yaml').existsSync(),
      isTrue,
    );
    expect(File('${dir.path}/meu_app/lib/main.dart').existsSync(), isTrue);
    expect(File('${dir.path}/meu_app/lib/app/app.dart').existsSync(), isTrue);
    expect(
      File('${dir.path}/meu_app/lib/app/app_bootstrap.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/app_controller.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/routes/app_routes.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/routes/app_router.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/themes/app_theme.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/themes/light_theme.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/themes/dark_theme.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/themes/app_colors.dart').existsSync(),
      isTrue,
    );
    expect(File('${dir.path}/meu_app/lib/core/core.dart').existsSync(), isTrue);
    expect(
      File('${dir.path}/meu_app/lib/core/device/device_orientation.dart')
          .existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/modules/home/home_context.dart')
          .existsSync(),
      isTrue,
    );
    expect(
      File(
        '${dir.path}/meu_app/lib/modules/home/features/counter/home_controller.dart',
      ).existsSync(),
      isTrue,
    );
    expect(
      File(
        '${dir.path}/meu_app/lib/modules/home/features/counter/home_page.dart',
      ).existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/test/widget_test.dart').existsSync(),
      isTrue,
    );
  });

  test('kortex create delega ao flutter create e pub get com flags', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_flutter_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final runner = _FakeProcessRunner();

    final code = runKortexCli(
      ['create', 'meu_app', '--platforms=windows,web', '--org=com.acme'],
      dir,
      processRunner: runner,
    );

    expect(code, 0);
    expect(runner.calls.length, 2);
    expect(runner.calls[0].executable, 'flutter');
    expect(runner.calls[0].arguments, [
      'create',
      '--no-pub',
      '--project-name',
      'meu_app',
      '--platforms',
      'windows,web',
      '--org',
      'com.acme',
      'meu_app',
    ]);
    expect(runner.calls[1].executable, 'flutter');
    expect(runner.calls[1].arguments, ['pub', 'get']);
  });

  test('kortex create --dry-run nao grava arquivos no disco', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_dry_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final runner = _FakeProcessRunner();

    final code = runKortexCli(
      ['create', 'meu_app', '--dry-run'],
      dir,
      processRunner: runner,
    );

    expect(code, 0);
    expect(runner.calls, isEmpty);
    expect(Directory('${dir.path}/meu_app').existsSync(), isFalse);
  });

  test('kortex init gera estrutura no diretorio atual (nao destrutivo)', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_init_');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(runKortexCli(['init', 'meu_app', '--no-pub'], dir), 0);
    expect(File('${dir.path}/lib/main.dart').existsSync(), isTrue);
    expect(
      File('${dir.path}/lib/modules/home/features/counter/home_page.dart')
          .existsSync(),
      isTrue,
    );
    expect(File('${dir.path}/pubspec.yaml').existsSync(), isTrue);

    // Nao destrutivo por padrao: segunda execucao falha sem --force.
    final mainFile = File('${dir.path}/lib/main.dart');
    mainFile.writeAsStringSync('SENTINEL');
    expect(runKortexCli(['init', 'meu_app', '--no-pub'], dir), 74);
    expect(mainFile.readAsStringSync(), 'SENTINEL');
  });

  test('kortex init preserva pubspec.yaml existente e injeta kortex_lib', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_init_merge_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final pubspec = File('${dir.path}/pubspec.yaml');
    pubspec.writeAsStringSync('''
name: existing_app
environment:
  sdk: ^3.13.5
dependencies:
  flutter:
    sdk: flutter
  http: ^1.0.0
''');

    expect(runKortexCli(['init', 'existing_app', '--no-pub'], dir), 0);
    final updated = pubspec.readAsStringSync();
    expect(updated, contains('http: ^1.0.0'));
    expect(updated, contains('kortex_lib:'));
  });

  test('kortex module gera fatia feature-first completa', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_mod_');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(runKortexCli(['module', 'clientes'], dir), 0);
    final base = '${dir.path}/lib/modules/clientes';
    expect(File('$base/clientes_context.dart').existsSync(), isTrue);
    expect(File('$base/domain/cliente.dart').existsSync(), isTrue);
    expect(File('$base/data/cliente_repository.dart').existsSync(), isTrue);
    expect(
      File('$base/features/listar_clientes/listar_clientes_controller.dart')
          .existsSync(),
      isTrue,
    );
    expect(
      File('$base/features/listar_clientes/listar_clientes_view.dart')
          .existsSync(),
      isTrue,
    );
    expect(
      File('$base/features/listar_clientes/listar_clientes_usecases.dart')
          .existsSync(),
      isTrue,
    );
    expect(
      File('$base/features/listar_clientes/usecases/listar_clientes.dart')
          .existsSync(),
      isTrue,
    );
  });

  test('kortex feature gera feature em modulo existente', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_feature_');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(runKortexCli(['module', 'clientes'], dir), 0);
    expect(runKortexCli(['feature', 'clientes', 'salvar_cliente'], dir), 0);
    final base = '${dir.path}/lib/modules/clientes/features/salvar_cliente';
    expect(File('$base/salvar_cliente_controller.dart').existsSync(), isTrue);
    expect(File('$base/salvar_cliente_view.dart').existsSync(), isTrue);
    expect(File('$base/salvar_cliente_usecases.dart').existsSync(), isTrue);
    expect(File('$base/usecases/salvar_cliente.dart').existsSync(), isTrue);
  });

  test('kortex page gera feature/view dentro do modulo', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_page_');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(runKortexCli(['page', 'clientes', 'detalhe_cliente'], dir), 0);
    final base = '${dir.path}/lib/modules/clientes/features/detalhe_cliente';
    expect(File('$base/detalhe_cliente_view.dart').existsSync(), isTrue);
    expect(File('$base/detalhe_cliente_controller.dart').existsSync(), isTrue);
  });
}

