/// Composition root da POC de tasks.
///
/// SRP: montar o `KortexScope` ligando stores, fachada de casos de uso e
/// controller. NAO faz: regra de negocio nem UI.
///
/// Patterns: Scoped Service Locator (sempre via `BuildContext`).
/// Dependencias: Flutter + `kortex` + camada `features` da POC.
library;

import 'package:kortex_lib/kortex_lib.dart';

import 'data/.index.dart';
import 'features/.index.dart';

/// Composition root for the tasks module providers.
abstract final class TasksContext {
  /// Root-level providers that expose tasks stores and use cases.
  static List<KortexProvider<dynamic>> rootProviders() => [
    KortexProvider<CategoryStore>(
      create: (_) => CategoryStore(),
    ),
    KortexProvider<TaskStore>(
      create: (_) => TaskStore(),
    ),
    KortexProvider<ITaskUseCases>(
      create: (scope) => TasksUseCases(
        categories: scope.read<CategoryStore>(),
        tasks: scope.read<TaskStore>(),
      ),
    ),
  ];

  /// Providers for the tasks list scope.
  static List<KortexProvider<dynamic>> listProviders({
    required ITaskUseCases useCases,
  }) => [
    KortexProvider<TasksController>(
      create: (_) => TasksController(useCases)
        ..refreshCategories()
        ..refresh(),
    ),
  ];
}
