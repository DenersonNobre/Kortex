import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

void main() {
  group('kortex module auto-wiring', () {
    test('wires new module into lib/app/app_module.dart idempotently', () {
      final dir = Directory.systemTemp.createTempSync('kortex_cli_autowire_');
      addTearDown(() => dir.deleteSync(recursive: true));

      final exitCreate = runKortexCli([
        'create',
        'wire_app',
        '--no-flutter-create',
        '--no-pub',
      ], dir);
      expect(exitCreate, KortexExitCodes.success);

      final appDir = Directory('${dir.path}${Platform.pathSeparator}wire_app');
      final exitModule = runKortexCli(['module', 'clientes'], appDir);
      expect(exitModule, KortexExitCodes.success);

      final appModuleFile = File(
        '${appDir.path}${Platform.pathSeparator}lib${Platform.pathSeparator}app${Platform.pathSeparator}app_module.dart',
      );
      final content = appModuleFile.readAsStringSync();
      expect(
        content,
        contains("import '../modules/clientes/clientes_context.dart';"),
      );
      expect(content, contains('const ClientesModule()'));

      // Re-running with --force does not duplicate import or module entry.
      final exitModuleForce = runKortexCli([
        'module',
        'clientes',
        '--force',
      ], appDir);
      expect(exitModuleForce, KortexExitCodes.success);
      final secondContent = appModuleFile.readAsStringSync();
      expect(
        RegExp(r"import '\.\./modules/clientes/clientes_context\.dart';")
            .allMatches(secondContent),
        hasLength(1),
      );
      expect(
        RegExp(r'ClientesModule\(').allMatches(secondContent),
        hasLength(1),
      );
    });

    test('--no-wire skips modifying lib/app/app_module.dart', () {
      final dir = Directory.systemTemp.createTempSync('kortex_cli_nowire_');
      addTearDown(() => dir.deleteSync(recursive: true));

      expect(
        runKortexCli([
          'create',
          'nowire_app',
          '--no-flutter-create',
          '--no-pub',
        ], dir),
        KortexExitCodes.success,
      );

      final appDir = Directory(
        '${dir.path}${Platform.pathSeparator}nowire_app',
      );
      expect(
        runKortexCli(['module', 'pedidos', '--no-wire'], appDir),
        KortexExitCodes.success,
      );

      final appModuleFile = File(
        '${appDir.path}${Platform.pathSeparator}lib${Platform.pathSeparator}app${Platform.pathSeparator}app_module.dart',
      );
      final content = appModuleFile.readAsStringSync();
      expect(content, isNot(contains('pedidos_context.dart')));
      expect(content, isNot(contains('PedidosModule')));
    });
  });
}
