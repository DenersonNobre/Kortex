import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

String _appModuleFixture() => r'''
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '../core/core.dart';
import '../modules/home/home_context.dart';
import 'routes/app_router.dart';
import 'themes/app_theme.dart';

class AppModule implements IKortexAppModule {
  AppModule({required this.router});
  final KortexRouter router;

  @override
  CoreProviders get coreProviders => [];

  @override
  List<IKortexModule> get modules => [HomeModule()];

  @override
  Widget buildApp(BuildContext context) => const SizedBox.shrink();
}
''';

void main() {
  group('module auto-wire', () {
    test('auto-registra modulo no app_module.dart por padrao', () {
      final dir = Directory.systemTemp.createTempSync('kortex_cli_wire_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final appModule = File(
        '${dir.path}${Platform.pathSeparator}lib${Platform.pathSeparator}app${Platform.pathSeparator}app_module.dart',
      );
      appModule.createSync(recursive: true);
      appModule.writeAsStringSync(_appModuleFixture());

      expect(runKortexCli(['module', 'clientes'], dir), 0);

      final content = appModule.readAsStringSync();
      expect(
        content,
        contains("import '../modules/clientes/clientes_context.dart';"),
      );
      expect(content, contains('ClientesModule()'));
      expect(content, contains('HomeModule()'));
    });

    test('auto-wire e idempotente', () {
      final dir = Directory.systemTemp.createTempSync('kortex_cli_wire_idem_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final appModule = File(
        '${dir.path}${Platform.pathSeparator}lib${Platform.pathSeparator}app${Platform.pathSeparator}app_module.dart',
      );
      appModule.createSync(recursive: true);
      appModule.writeAsStringSync(_appModuleFixture());

      expect(runKortexCli(['module', 'clientes'], dir), 0);
      expect(runKortexCli(['module', 'clientes', '--force'], dir), 0);

      final content = appModule.readAsStringSync();
      expect(
        "import '../modules/clientes/clientes_context.dart';"
            .allMatches(content)
            .length,
        1,
      );
      expect('ClientesModule()'.allMatches(content).length, 1);
    });

    test('--no-wire nao altera app_module.dart', () {
      final dir = Directory.systemTemp.createTempSync('kortex_cli_nowire_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final appModule = File(
        '${dir.path}${Platform.pathSeparator}lib${Platform.pathSeparator}app${Platform.pathSeparator}app_module.dart',
      );
      appModule.createSync(recursive: true);
      final original = _appModuleFixture();
      appModule.writeAsStringSync(original);

      expect(runKortexCli(['module', 'clientes', '--no-wire'], dir), 0);

      expect(appModule.readAsStringSync(), original);
    });
  });
}
