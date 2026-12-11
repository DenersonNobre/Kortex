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

/// Runs `flutter` inside [workingDirectory], retrying `pub get` with the
/// shared pub cache when the offline resolution fails for cache reasons.
Future<ProcessResult> runFlutter(
  String flutter,
  List<String> args,
  Directory workingDirectory,
) async {
  var result = await Process.run(
    flutter,
    args,
    workingDirectory: workingDirectory.path,
  );
  if (args.isNotEmpty &&
      args.first == 'pub' &&
      result.exitCode != 0 &&
      (result.stderr as String).contains('cache')) {
    final pubCache = Platform.environment['PUB_CACHE'];
    if (pubCache == null) {
      // Sem PUB_CACHE no ambiente nao ha para onde apontar o retry offline:
      // pular com motivo claro em vez de adivinhar caminho de maquina.
      return ProcessResult(-1, 0, '', 'skipped: PUB_CACHE not set');
    }
    final env = {...Platform.environment, 'PUB_CACHE': pubCache};
    result = await Process.run(
      flutter,
      args,
      workingDirectory: workingDirectory.path,
      environment: env,
    );
  }
  return result;
}

/// Verifies that every relative import of a generated Dart file resolves to
/// an existing file next to it (package:/dart: imports are ignored).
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
    test(
      'flutter pub get + flutter analyze do app gerado saem limpos',
      () async {
        final flutter = resolveFlutterExecutable();
        if (flutter == null) {
          markTestSkipped('flutter nao disponivel no PATH desta maquina');
        }
        final dir = newTempDir('create');
        expect(runKortexCli(['create', 'demo_app'], dir), 0);

        final appDir = Directory(
          '${dir.path}${Platform.pathSeparator}demo_app',
        );
        final pubGet = await runFlutter(flutter!, [
          'pub',
          'get',
          '--offline',
        ], appDir);
        expect(
          pubGet.exitCode,
          0,
          reason: 'pub get falhou:\n${pubGet.stdout}\n${pubGet.stderr}',
        );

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
      },
      timeout: Timeout(Duration(minutes: 15)),
    );
  });

  group(
    'page: saida self-contained (roda isolada sem KortexScope externo)',
    () {
      test('page envolve o Scaffold em KortexScope com KortexProvider', () {
        final dir = newTempDir('page_self');
        expect(runKortexCli(['page', 'work_orders', 'detail'], dir), 0);

        final pageFile = File(
          '${dir.path}/lib/modules/work_orders/ui/detail_page.dart',
        );
        final content = pageFile.readAsStringSync();

        expect(
          content,
          contains('KortexScope('),
          reason:
              'page gerada depende de KortexScope externo; '
              'standalone quebra em runtime (context.readKortex sem provider)',
        );
        expect(
          content,
          contains('KortexProvider<DetailController>('),
          reason: 'page gerada nao provisiona o proprio controller',
        );
        expect(content, contains('create: (context) => DetailController()'));
      });
    },
  );

  group('module: consistencia entre arquivos gerados', () {
    test('controller existe e a rota importa page + controller', () {
      final dir = newTempDir('mod_consistency');
      expect(runKortexCli(['module', 'work_orders'], dir), 0);

      final base = '${dir.path}/lib/modules/work_orders/ui';
      final controllerFile = File('$base/work_orders_controller.dart');
      final pageFile = File('$base/work_orders_page.dart');
      final routesFile = File('$base/work_orders_routes.dart');

      expect(controllerFile.existsSync(), isTrue);
      expect(pageFile.existsSync(), isTrue);
      expect(routesFile.existsSync(), isTrue);

      final controller = controllerFile.readAsStringSync();
      expect(controller, contains('class WorkOrdersController'));
      expect(controller, contains('IKortexController'));

      final routes = routesFile.readAsStringSync();
      expect(routes, contains("import 'work_orders_controller.dart';"));
      expect(routes, contains("import 'work_orders_page.dart';"));

      requireRelativeImportsResolve(controllerFile);
      requireRelativeImportsResolve(pageFile);
      requireRelativeImportsResolve(routesFile);
    });

    test('snapshot-lite: create tem pubspec/main/app/rotas', () {
      final dir = newTempDir('create_snapshot');
      expect(runKortexCli(['create', 'snap_app'], dir), 0);

      expect(File('${dir.path}/snap_app/pubspec.yaml').existsSync(), isTrue);
      expect(File('${dir.path}/snap_app/lib/main.dart').existsSync(), isTrue);
      expect(
        File('${dir.path}/snap_app/lib/app/app.dart').existsSync(),
        isTrue,
      );
      expect(
        File('${dir.path}/snap_app/lib/app/routes/app_routes.dart')
            .existsSync(),
        isTrue,
      );
      expect(
        File('${dir.path}/snap_app/lib/app/routes/app_pages.dart').existsSync(),
        isTrue,
      );
    });

    test('snapshot-lite: module tem ui/domain/data/features', () {
      final dir = newTempDir('module_snapshot');
      expect(runKortexCli(['module', 'work_orders'], dir), 0);

      for (final sub in ['ui', 'domain', 'data', 'features']) {
        expect(
          Directory('${dir.path}/lib/modules/work_orders/$sub').existsSync(),
          isTrue,
          reason: 'fatia vertical incompleta: falta $sub/',
        );
      }
    });
  });
}
