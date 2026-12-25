/// Composition root da POC de tasks.
library;

import 'package:go_router/go_router.dart'; // ignore: depend_on_referenced_packages
import 'package:kortex_lib/kortex_lib.dart';

import 'data/.index.dart';
import 'features/presentation/tasks_controller.dart';
import 'features/presentation/tasks_usecases.dart';

/// Composition root for the tasks module providers.
class TasksModule extends IKortexRoutedModule {
  @override
  RepoProviders get repositories => [
    bindRepo<CategoryStore>((_) => CategoryStore()),
    bindRepo<TaskStore>((_) => TaskStore()),
  ];

  @override
  UseCaseProviders get useCases => [
    bindUseCase<ITaskUseCases>(
      (scope) => TasksUseCases(
        categories: scope.read<CategoryStore>(),
        tasks: scope.read<TaskStore>(),
      ),
    ),
  ];

  @override
  List<RouteBase> get routes => const [];

  /// Providers for the tasks list scope.
  static IKortexModule list({required ITaskUseCases useCases}) =>
      _TasksListModule(useCases);
}

class _TasksListModule extends IKortexModule {
  _TasksListModule(this._useCases);

  final ITaskUseCases _useCases;

  @override
  ControllerProviders get controllers => [
    bindController<TasksController>(
      (_) => TasksController(_useCases)
        ..refreshCategories()
        ..refresh(),
    ),
  ];
}
