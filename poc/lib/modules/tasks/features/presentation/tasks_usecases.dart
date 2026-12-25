/// Fachada de casos de uso do módulo de tasks (`ITaskUseCases`).
///
/// SRP: agregar os casos de uso num único contrato injetável, evitando
/// over-injection no controller. NÃO faz: regra de negócio (vive nos
/// commands/queries) nem I/O.
///
/// Patterns: Facade de UseCases (CQRS sem Mediator).
/// Dependências: commands e queries (puro, sem UI).
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../domain/.index.dart';
import '../usecases/.index.dart';
import '../dtos/task_row.dart';

/// Contrato único consumido pelo controller (1 dependência).
abstract interface class ITaskUseCases implements IKortexUseCases {
  /// Lista todas as tasks com categorias resolvidas.
  List<TaskRow> listAll();

  /// Filtra por categoria (`null` = sem categoria).
  List<TaskRow> listByCategory(int? categoryId);

  /// Lista as categorias ordenadas por `id`.
  List<Category> listCategories();

  /// Cria task (categoria opcional previamente existente).
  AppResult<Task> create(String rawTitle, {int? categoryId});

  /// Inverte `done` da task.
  AppResult<Task> toggle(int id);

  /// Remove e devolve a removida.
  AppResult<Task> remove(int id);

  /// Vincula (`categoryId`) ou desvincula (`null`) a categoria.
  AppResult<Task> assignCategory(int taskId, int? categoryId);

  /// Cria categoria com VOs validados.
  AppResult<Category> createCategory(String name, String color);

  /// Exclui categoria livre, devolvendo a excluída.
  AppResult<Category> deleteCategory(int id);
}

/// Implementação padrão compondo commands e queries.
class TasksUseCases implements ITaskUseCases {
  /// Monta a fachada sobre os repositórios [tasks] e [categories].
  TasksUseCases({
    required ITaskRepository tasks,
    required ICategoryRepository categories,
  }) : _listQuery = TasksListQuery(tasks, categories),
       _listCategories = CategoriesListQuery(categories),
       _assign = TaskCategoryAssignCommand(tasks, categories),
       _createCategory = CategoryCreateCommand(categories),
       _deleteCategory = CategoryDeleteCommand(categories, tasks),
       _create = TaskCreateCommand(tasks, categories),
       _toggle = TaskToggleCommand(tasks),
       _remove = TaskRemoveCommand(tasks);

  final TasksListQuery _listQuery;
  final CategoriesListQuery _listCategories;
  final TaskCreateCommand _create;
  final TaskToggleCommand _toggle;
  final TaskRemoveCommand _remove;
  final TaskCategoryAssignCommand _assign;
  final CategoryCreateCommand _createCategory;
  final CategoryDeleteCommand _deleteCategory;

  @override
  List<TaskRow> listAll() => _listQuery.all();

  @override
  List<TaskRow> listByCategory(int? categoryId) =>
      _listQuery.byCategory(categoryId);

  @override
  List<Category> listCategories() => _listCategories();

  @override
  AppResult<Task> create(String rawTitle, {int? categoryId}) =>
      _create(rawTitle, categoryId: categoryId);

  @override
  AppResult<Task> toggle(int id) => _toggle(id);

  @override
  AppResult<Task> remove(int id) => _remove(id);

  @override
  AppResult<Task> assignCategory(int taskId, int? categoryId) =>
      _assign(taskId, categoryId);

  @override
  AppResult<Category> createCategory(String name, String color) =>
      _createCategory(name, color);

  @override
  AppResult<Category> deleteCategory(int id) => _deleteCategory(id);
}
