import 'dart:io';

import '../templates/entity_template.dart';
import '../templates/feature_controller_template.dart';
import '../templates/feature_usecases_template.dart';
import '../templates/feature_view_template.dart';
import '../templates/module_context_template.dart';
import '../templates/repository_template.dart';
import '../templates/usecase_template.dart';
import '../utils/cli_command.dart';
import '../utils/cli_errors.dart';
import '../utils/cli_exit_codes.dart';
import '../utils/cli_file_writer.dart';
import '../utils/cli_options.dart';
import '../utils/cli_path_guard.dart';
import '../utils/naming.dart';

class CreateModuleCommand implements IKortexCliCommand {
  const CreateModuleCommand(this._writer);

  static const KortexPathGuard _guard = KortexPathGuard();

  final ICliFileWriter _writer;

  @override
  String get name => 'module';

  @override
  String get usage =>
      'kortex module <module_name> [entity] [opcoes] Cria módulo feature-first (base + feature inicial)';

  @override
  void printHelp() {
    stdout.writeln('Uso:');
    stdout.writeln(
      '  kortex module <module_name> [entity] [opcoes] Cria módulo feature-first (base + feature inicial)',
    );
    stdout.writeln('');
    stdout.writeln('Argumentos:');
    stdout.writeln('  module_name              Nome do modulo (snake_case)');
    stdout.writeln(
      '  entity                   Nome da entidade (opcional; default: singular de module_name)',
    );
    stdout.writeln('');
    stdout.writeln('Opcoes:');
    stdout.writeln(
      '  --force                  Sobrescreve arquivos gerados existentes',
    );
    stdout.writeln(
      '  --no-wire                Nao auto-registra o modulo no app_module.dart',
    );
    stdout.writeln('');
    stdout.writeln('Exemplos:');
    stdout.writeln('  kortex module clientes');
    stdout.writeln('  kortex module clientes cliente');
    stdout.writeln('  kortex module pedidos pedido --force');
    stdout.writeln('  kortex module clientes --no-wire');
  }

  @override
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  }) {
    if (args.isEmpty) {
      throw const KortexUsageError(
        'Usage: kortex module <module_name> [entity].',
      );
    }
    final moduleName = _guard.requireValidName(args[0], field: 'module name');
    final entityName = _guard.requireValidName(
      args.length > 1 ? args[1] : toEntityName(moduleName),
      field: 'entity name',
    );
    final modulePascal = toPascalCase(moduleName);
    final entityPascal = toPascalCase(entityName);
    final featureName = 'listar_$moduleName';
    final featurePascal = toPascalCase(featureName);
    final featureLabel = 'Listar $modulePascal';
    final base = 'lib/modules/$moduleName';
    final featureBase = '$base/features/$featureName';

    final files = <(String, String)>[
      (
        '$base/${moduleName}_context.dart',
        moduleContextTemplate(
          moduleName: moduleName,
          modulePascal: modulePascal,
          entityName: entityName,
          entityPascal: entityPascal,
          featureName: featureName,
          featurePascal: featurePascal,
        ),
      ),
      ('$base/domain/$entityName.dart', entityTemplate(entityPascal)),
      (
        '$base/data/${entityName}_repository.dart',
        repositoryTemplate(moduleName, entityName, entityPascal),
      ),
      (
        '$featureBase/${featureName}_controller.dart',
        featureControllerTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
        ),
      ),
      (
        '$featureBase/${featureName}_view.dart',
        featureViewTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
          featureLabel,
        ),
      ),
      (
        '$featureBase/${featureName}_usecases.dart',
        featureUsecasesTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
        ),
      ),
      (
        '$featureBase/usecases/$featureName.dart',
        usecaseTemplate(
          moduleName,
          entityName,
          entityPascal,
          featureName,
          featurePascal,
        ),
      ),
    ];

    _guard.requireWritable(
      workingDirectory,
      files.map((file) => file.$1).toList(),
      force: force,
    );
    for (final (relativePath, content) in files) {
      _writer.writeFile(workingDirectory, relativePath, content, force: force);
    }

    final wire = options?.wire ?? true;
    final dryRun = options?.dryRun ?? false;
    if (wire && !dryRun) {
      _wireModuleInAppModule(
        workingDirectory,
        moduleName: moduleName,
        modulePascal: modulePascal,
      );
    }

    stdout.writeln('Módulo "$moduleName" criado em $base');
    return KortexExitCodes.success;
  }

  void _wireModuleInAppModule(
    Directory workingDirectory, {
    required String moduleName,
    required String modulePascal,
  }) {
    final appModulePath =
        '${workingDirectory.path}'
        '${Platform.pathSeparator}lib'
        '${Platform.pathSeparator}app'
        '${Platform.pathSeparator}app_module.dart';
    final appModuleFile = File(appModulePath);
    if (!appModuleFile.existsSync()) {
      return;
    }

    final original = appModuleFile.readAsStringSync();
    var updated = original;

    final importLine =
        "import '../modules/$moduleName/${moduleName}_context.dart';";
    final contextFile = File(
      '${workingDirectory.path}${Platform.pathSeparator}lib${Platform.pathSeparator}modules${Platform.pathSeparator}$moduleName${Platform.pathSeparator}${moduleName}_context.dart',
    );
    final contextSource = contextFile.existsSync()
        ? contextFile.readAsStringSync()
        : '';
    final className = contextSource.contains('class ${modulePascal}Context')
        ? '${modulePascal}Context'
        : '${modulePascal}Module';
    final moduleInstance = '$className()';

    final hasImport = updated.contains(importLine);
    final hasModule = RegExp(
      '\\b(?:${RegExp.escape(modulePascal)}Module|${RegExp.escape(modulePascal)}Context)\\s*\\(',
    ).hasMatch(updated);

    if (!hasImport) {
      updated = _insertImport(updated, importLine, moduleName);
    }

    if (!hasModule) {
      updated = _insertModule(updated, moduleInstance);
    }

    if (updated != original) {
      appModuleFile.writeAsStringSync(updated);
      stdout.writeln(
        'Modulo "$moduleName" registrado em lib/app/app_module.dart',
      );
    }
  }

  String _insertImport(String content, String importLine, String moduleName) {
    final importPattern = RegExp(
      r"^import\s+'../modules/[^']+';\s*$",
      multiLine: true,
    );
    final matches = importPattern.allMatches(content).toList();
    if (matches.isNotEmpty) {
      final last = matches.last;
      return content.replaceRange(last.end, last.end, '\n$importLine');
    }

    final anyImport = RegExp(r"^import\s+'[^']+';\s*$", multiLine: true);
    final anyMatches = anyImport.allMatches(content).toList();
    if (anyMatches.isNotEmpty) {
      final last = anyMatches.last;
      return content.replaceRange(last.end, last.end, '\n$importLine');
    }

    return '$importLine\n$content';
  }

  String _insertModule(String content, String moduleInstance) {
    final modulesBlock = RegExp(
      r'(List<IKortexModule>\s+get\s+modules\s*=>\s*\[)([\s\S]*?)(\];)',
    );
    final match = modulesBlock.firstMatch(content);
    if (match == null) {
      return content;
    }

    final prefix = match.group(1)!;
    final inner = match.group(2) ?? '';
    final suffix = match.group(3)!;

    if (inner.trim().isEmpty) {
      return content.replaceRange(
        match.start,
        match.end,
        '$prefix$moduleInstance$suffix',
      );
    }

    if (!inner.contains('\n')) {
      final trimmedRight = inner.trimRight();
      final needsComma = !trimmedRight.trim().endsWith(',');
      return content.replaceRange(
        match.start,
        match.end,
        '$prefix$trimmedRight${needsComma ? ',' : ''} $moduleInstance$suffix',
      );
    }

    final trimmedRight = inner.trimRight();
    final needsComma = !trimmedRight.trim().endsWith(',');
    final indentMatches = RegExp(r'\n(\s*)[^\n\s]').allMatches(inner).toList();
    final indent = indentMatches.isNotEmpty
        ? indentMatches.last.group(1)!
        : '        ';
    final closingIndentMatch = RegExp(r'\n(\s*)$').firstMatch(inner);
    final closingIndent = closingIndentMatch?.group(1) ?? '      ';
    final replacement =
        '$prefix$trimmedRight${needsComma ? ',' : ''}\n$indent$moduleInstance,\n$closingIndent$suffix';
    return content.replaceRange(match.start, match.end, replacement);
  }
}
