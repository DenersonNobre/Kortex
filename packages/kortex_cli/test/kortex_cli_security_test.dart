import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

void main() {
  Directory newTempDir(String suffix) {
    final dir = Directory.systemTemp.createTempSync(
      'kortex_cli_sec_${suffix}_',
    );
    addTearDown(() => dir.deleteSync(recursive: true));
    return dir;
  }

  group('traversal e caminhos absolutos sao bloqueados', () {
    test('create com .. escreve fora da raiz? nao: falha com 64', () {
      final dir = newTempDir('traversal');
      final marker = 'kortex_escape_${dir.path.hashCode}_probe';

      final exitCode = runKortexCli(['create', '../$marker'], dir);

      expect(exitCode, 64);
      final escaped = Directory(
        '${dir.parent.path}${Platform.pathSeparator}$marker',
      );
      expect(escaped.existsSync(), isFalse);
    });

    test('module com segmento .. no nome falha com 64', () {
      final dir = newTempDir('mod_traversal');
      final marker = 'kortex_mod_${dir.path.hashCode}_probe';

      final exitCode = runKortexCli([
        'module',
        '..${Platform.pathSeparator}$marker',
      ], dir);

      expect(exitCode, 64);
      expect(Directory('${dir.path}/lib').existsSync(), isFalse);
    });

    test('page com caminho absoluto no modulo falha com 64', () {
      final dir = newTempDir('abs_path');
      final probe =
          '${dir.parent.path}${Platform.pathSeparator}'
          'kortex_abs_${dir.path.hashCode}_probe';

      final exitCode = runKortexCli(['page', probe, 'detail'], dir);

      expect(exitCode, 64);
      expect(Directory('$probe/ui').existsSync(), isFalse);
    });
  });

  group('links de diretorio nao redirecionam escritas para fora da raiz', () {
    test('module rejeita junction/symlink e preserva destino externo', () {
      final sandbox = newTempDir('directory_link');
      final project = Directory('${sandbox.path}/project')..createSync();
      final outside = Directory('${sandbox.path}/outside')..createSync();
      final linkedModules = Directory('${project.path}/lib/modules');
      Directory('${project.path}/lib').createSync();
      final sentinel = File('${outside.path}/sentinel.txt')
        ..writeAsStringSync('preserve');
      _createDirectoryLink(linkedModules, outside);
      addTearDown(() => linkedModules.deleteSync());

      final exitCode = runKortexCli(['module', 'clients'], project);

      expect(exitCode, 64);
      expect(sentinel.readAsStringSync(), 'preserve');
      expect(Directory('${outside.path}/clients').existsSync(), isFalse);
    });
  });

  group('sobrescrita exige --force', () {
    test('create sobre app existente falha e preserva conteudo', () {
      final dir = newTempDir('overwrite');
      expect(runKortexCli(['create', 'app_x'], dir), 0);

      final mainFile = File('${dir.path}/app_x/lib/main.dart');
      mainFile.writeAsStringSync('SENTINEL');

      final exitCode = runKortexCli(['create', 'app_x'], dir);

      expect(exitCode, 74);
      expect(mainFile.readAsStringSync(), 'SENTINEL');
    });

    test('create com --force sobrescreve', () {
      final dir = newTempDir('force');
      expect(runKortexCli(['create', 'app_x'], dir), 0);

      final mainFile = File('${dir.path}/app_x/lib/main.dart');
      mainFile.writeAsStringSync('SENTINEL');

      expect(runKortexCli(['create', 'app_x', '--force'], dir), 0);
      expect(mainFile.readAsStringSync(), isNot('SENTINEL'));
    });

    test('module sobre fatia existente falha sem --force', () {
      final dir = newTempDir('mod_overwrite');
      expect(runKortexCli(['module', 'orders'], dir), 0);

      final contextFile = File(
        '${dir.path}/lib/modules/orders/orders_context.dart',
      );
      contextFile.writeAsStringSync('SENTINEL');

      expect(runKortexCli(['module', 'orders'], dir), 74);
      expect(contextFile.readAsStringSync(), 'SENTINEL');
    });

    test('page sobre feature existente falha sem --force', () {
      final dir = newTempDir('page_overwrite');
      expect(runKortexCli(['page', 'orders', 'detail'], dir), 0);

      final viewFile = File(
        '${dir.path}/lib/modules/orders/features/detail/detail_view.dart',
      );
      viewFile.writeAsStringSync('SENTINEL');

      expect(runKortexCli(['page', 'orders', 'detail'], dir), 74);
      expect(viewFile.readAsStringSync(), 'SENTINEL');
    });
  });

  group('erros de uso retornam 64', () {
    test('comando invalido retorna 64', () {
      final dir = newTempDir('invalid_cmd');
      expect(runKortexCli(['frobnicate'], dir), 64);
    });

    test('argumentos insuficientes retornam 64', () {
      final dir = newTempDir('missing_args');
      expect(runKortexCli(['create'], dir), 64);
      expect(runKortexCli(['page', 'orders'], dir), 64);
      expect(dir.listSync(), isEmpty);
    });
  });

  group('nomes fora da whitelist sao rejeitados antes de tocar disco', () {
    const invalidInvocations = <List<String>>[
      ['create', ''],
      ['create', 'a b'],
      ['module', '/'],
      ['module', 'orders/ui'],
      ['page', 'work orders', 'detail'],
      ['page', 'orders', 'de tail'],
    ];

    for (final invocation in invalidInvocations) {
      test('${invocation.join(" ")} retorna 64 e nao cria nada', () {
        final dir = newTempDir('whitelist');
        expect(runKortexCli(invocation, dir), 64);
        expect(dir.listSync(), isEmpty);
      });
    }
  });
}

void _createDirectoryLink(Directory link, Directory target) {
  if (Platform.isWindows) {
    final command =
        "New-Item -ItemType Junction -Path '${link.path}' "
        "-Target '${target.path}' | Out-Null";
    final result = Process.runSync('powershell.exe', [
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      command,
    ]);
    expect(
      result.exitCode,
      0,
      reason:
          'Nao foi possivel criar junction: ${result.stderr}${result.stdout}',
    );
    return;
  }
  Link(link.path).createSync(target.path);
}
