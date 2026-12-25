import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

Directory newTempDir(String suffix) {
  final dir = Directory.systemTemp.createTempSync('kortex_cli_gen_${suffix}_');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

String? resolveFlutterExecutable() {
  final pathEnv =
      Platform.environment['PATH'] ?? Platform.environment['Path'] ?? '';
  final pathSeparator = Platform.isWindows ? ';' : ':';
  for (final rawDir in pathEnv.split(pathSeparator)) {
    final dir = rawDir.trim();
    if (dir.isEmpty) {
      continue;
    }
    final names = Platform.isWindows ? ['flutter.bat', 'flutter'] : ['flutter'];
    for (final name in names) {
      final candidate = File('$dir${Platform.pathSeparator}$name');
      if (candidate.existsSync()) {
        return candidate.path;
      }
    }
  }
  return null;
}

Future<ProcessResult> runFlutter(
  String flutter,
  List<String> args,
  Directory workingDirectory,
) async {
  return Process.run(flutter, args, workingDirectory: workingDirectory.path);
}

void requireRelativeImportsResolve(File dartFile) {
  final pattern = RegExp(r'''^\s*import\s+'([^']+)';''', multiLine: true);
  for (final match in pattern.allMatches(dartFile.readAsStringSync())) {
    final target = match.group(1)!;
    if (target.startsWith('dart:') || target.startsWith('package:')) {
      continue;
    }
    final resolved = File(
      '${dartFile.parent.path}${Platform.pathSeparator}$target',
    );
    expect(
      resolved.existsSync(),
      isTrue,
      reason:
          'Import nao resolvido em ${dartFile.path}: import \'$target\' '
          '(arquivo ausente: ${resolved.path})',
    );
  }
}

void main() {
  group('create: scaffold compila de verdade (pub get + analyze reais)', () {
    test('flutter pub get + flutter analyze do app gerado saem limpos', () async {
      final flutter = resolveFlutterExecutable();
      if (flutter == null) {
        markTestSkipped('flutter nao disponivel no PATH desta maquina');
      }
      final dir = newTempDir('create');
      expect(runKortexCli(['create', 'demo_app'], dir), 0);

      final appDir = Directory('${dir.path}${Platform.pathSeparator}demo_app');
      expect(runKortexCli(['module', 'clientes'], appDir), 0);
      expect(
        runKortexCli(['feature', 'clientes', 'salvar_cliente'], appDir),
        0,
      );
      expect(runKortexCli(['page', 'clientes', 'detalhe_cliente'], appDir), 0);
      expect(
        File('${appDir.path}${Platform.pathSeparator}.gitignore').existsSync(),
        isTrue,
      );
      expect(
        File('${appDir.path}${Platform.pathSeparator}analysis_options.yaml')
            .existsSync(),
        isTrue,
      );

      final repoRoot = Directory.current.parent.parent.path.replaceAll(
        '\\',
        '/',
      );
      File('${appDir.path}${Platform.pathSeparator}pubspec_overrides.yaml')
          .writeAsStringSync('''
dependency_overrides:
  kortex:
    path: $repoRoot/packages/kortex_state
  kortex_core:
    path: $repoRoot/packages/kortex_core
  kortex_widgets:
    path: $repoRoot/packages/kortex_widgets
  kortex_router:
    path: $repoRoot/packages/kortex_router
  kortex_lib:
    path: $repoRoot/packages/kortex_lib
''');
      await runFlutter(flutter!, ['pub', 'get'], appDir);

      final analyze = await runFlutter(flutter, ['analyze'], appDir);
      final analyzeOutput = '${analyze.stdout}${analyze.stderr}';
      expect(
        analyze.exitCode,
        0,
        reason: 'analyze do app gerado falhou:\n$analyzeOutput',
      );
      expect(
        analyzeOutput,
        isNot(contains('error •')),
        reason: 'analyze do app gerado reportou erros:\n$analyzeOutput',
      );
      expect(
        analyzeOutput,
        isNot(contains('warning •')),
        reason: 'analyze do app gerado reportou warnings:\n$analyzeOutput',
      );

      final widgetTest = await runFlutter(flutter, ['test'], appDir);
      expect(
        widgetTest.exitCode,
        0,
        reason:
            'flutter test do app gerado falhou:\n${widgetTest.stdout}\n${widgetTest.stderr}',
      );
    }, timeout: Timeout(Duration(minutes: 15)));
  });

  group('module: estrutura feature-first consistente', () {
    test('module gera context/domain/data/features com imports resolvidos', () {
      final dir = newTempDir('mod_consistency');
      expect(runKortexCli(['module', 'clientes'], dir), 0);

      final base = '${dir.path}/lib/modules/clientes';
      final contextFile = File('$base/clientes_context.dart');
      final entityFile = File('$base/domain/cliente.dart');
      final repoFile = File('$base/data/cliente_repository.dart');
      final controllerFile = File(
        '$base/features/listar_clientes/listar_clientes_controller.dart',
      );
      final viewFile = File(
        '$base/features/listar_clientes/listar_clientes_view.dart',
      );
      final usecasesFile = File(
        '$base/features/listar_clientes/listar_clientes_usecases.dart',
      );
      final queryFile = File(
        '$base/features/listar_clientes/usecases/listar_clientes.dart',
      );

      for (final file in [
        contextFile,
        entityFile,
        repoFile,
        controllerFile,
        viewFile,
        usecasesFile,
        queryFile,
      ]) {
        expect(
          file.existsSync(),
          isTrue,
          reason: 'arquivo ausente: ${file.path}',
        );
        requireRelativeImportsResolve(file);
      }

      final context = contextFile.readAsStringSync();
      expect(context, contains('KortexScope('));
      expect(context, contains('KortexProvider<ListarClientesController>'));
      expect(context, contains('ListarClientesView()'));

      final controller = controllerFile.readAsStringSync();
      expect(controller, contains('class ListarClientesController'));
      expect(controller, contains('extends IKortexController'));
      expect(controller, contains('KortexResource<List<Cliente>>'));
    });

    test('snapshot-lite: create tem pubspec/main/app/rotas', () {
      final dir = newTempDir('create_snapshot');
      expect(
        runKortexCli([
          'create',
          'snap_app',
          '--no-flutter-create',
          '--no-pub',
        ], dir),
        0,
      );

      expect(File('${dir.path}/snap_app/pubspec.yaml').existsSync(), isTrue);
      expect(File('${dir.path}/snap_app/lib/main.dart').existsSync(), isTrue);
      expect(
        File('${dir.path}/snap_app/lib/app/app_module.dart').existsSync(),
        isTrue,
      );
      expect(
        File('${dir.path}/snap_app/lib/app/app_shell.dart').existsSync(),
        isTrue,
      );
      expect(
        File('${dir.path}/snap_app/lib/app/routes/app_routes.dart')
            .existsSync(),
        isTrue,
      );
      expect(
        File('${dir.path}/snap_app/lib/app/routes/app_router.dart')
            .existsSync(),
        isTrue,
      );
    });

    test('snapshot-lite: module tem domain/data/features', () {
      final dir = newTempDir('module_snapshot');
      expect(runKortexCli(['module', 'clientes'], dir), 0);

      for (final sub in ['domain', 'data', 'features']) {
        expect(
          Directory('${dir.path}/lib/modules/clientes/$sub').existsSync(),
          isTrue,
          reason: 'fatia vertical incompleta: falta $sub/',
        );
      }
      expect(
        File('${dir.path}/lib/modules/clientes/clientes_context.dart')
            .existsSync(),
        isTrue,
      );
    });
  });
}
