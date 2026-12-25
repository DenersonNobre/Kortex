/// Composition root da POC de tasks.
library;

import 'package:kortex_lib/kortex_lib.dart';

import 'data/.index.dart';
import 'features/.index.dart';

/// Composition root for the tasks module providers.
class TasksModule extends IKortexModule {
  @override
  List<KortexProvider<dynamic>> get repositories => [
    bindRepo<CategoryStore>((_) => CategoryStore()),
    bindRepo<TaskStore>((_) => TaskStore()),
  ];

  @override
  List<KortexProvider<dynamic>> get useCases => [
    bindUseCase<ITaskUseCases>(
      (scope) => TasksUseCases(
        categories: scope.read<CategoryStore>(),
        tasks: scope.read<TaskStore>(),
      ),
    ),
  ];

  /// Providers for the tasks list scope.
  static IKortexModule list({required ITaskUseCases useCases}) =>
      _TasksListModule(useCases);

  /// Root-level providers that expose tasks stores and use cases.
  static List<KortexProvider<dynamic>> rootProviders() =>
      TasksModule().providers;

  /// Providers for the tasks list scope.
  static List<KortexProvider<dynamic>> listProviders({
    required ITaskUseCases useCases,
  }) => _TasksListModule(useCases).providers;
}

class _TasksListModule extends IKortexModule {
  _TasksListModule(this._useCases);

  final ITaskUseCases _useCases;

  @override
  List<KortexProvider<dynamic>> get controllers => [
    bindController<TasksController>(
      (_) => TasksController(_useCases)
        ..refreshCategories()
        ..refresh(),
    ),
  ];
}

/// Backward-compatible alias for previous static context name.
typedef TasksContext = TasksModule;
