import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

void main() {
  test('kortex help retorna 0', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_help_');
    addTearDown(() => dir.deleteSync(recursive: true));
    expect(runKortexCli(['help'], dir), 0);
  });

  test('kortex create gera estrutura canonica', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_app_');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(runKortexCli(['create', 'meu_app'], dir), 0);
    expect(File('${dir.path}/meu_app/lib/main.dart').existsSync(), isTrue);
    expect(File('${dir.path}/meu_app/lib/app/app.dart').existsSync(), isTrue);
    expect(
      File('${dir.path}/meu_app/lib/app/routes/app_routes.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/routes/app_router.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/home/home_controller.dart')
          .existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/lib/app/home/home_page.dart').existsSync(),
      isTrue,
    );
    expect(
      File('${dir.path}/meu_app/test/widget_test.dart').existsSync(),
      isTrue,
    );
  });

  test('kortex init gera estrutura no diretorio atual (nao destrutivo)', () {
    final dir = Directory.systemTemp.createTempSync('kortex_cli_init_');
    addTearDown(() => dir.deleteSync(recursive: true));

    expect(runKortexCli(['init', 'meu_app'], dir), 0);
    expect(File('${dir.path}/lib/main.dart').existsSync(), isTrue);
    expect(
      File('${dir.path}/lib/app/home/home_page.dart').existsSync(),
      isTrue,
    );
    expect(File('${dir.path}/pubspec.yaml').existsSync(), isTrue);

    // Nao destrutivo por padrao: segunda execucao falha sem --force.
    final mainFile = File('${dir.path}/lib/main.dart');
    mainFile.writeAsStringSync('SENTINEL');
    expect(runKortexCli(['init', 'meu_app'], dir), 74);
    expect(mainFile.readAsStringSync(), 'SENTINEL');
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
