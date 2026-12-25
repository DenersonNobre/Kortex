/// Mutação de exclusão de categoria (`DeleteCategoryCommand`).
///
/// SRP: excluir com invariante "categoria em uso não exclui".
/// NÃO faz: excluir tasks (só bloqueia enquanto referenciada).
///
/// Patterns: Command coordenando dois agregados (guarda cross-aggregate).
/// Dependências: ports dos dois agregados (puro).
library;

import 'package:poc/core/core.dart';

import '../../domain/repositories/task_repository.dart';
import '../../domain/failures/category_failures.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/entities/category.dart';

/// Exclui categoria livre, devolvendo a excluída.
class CategoryDeleteCommand {
  /// Cria o command sobre [categories] e [tasks].
  const CategoryDeleteCommand(this._categories, this._tasks);

  final ICategoryRepository _categories;
  final ITaskRepository _tasks;

  /// Exclui, ou `Fail` (`CATEGORY_NOT_FOUND`, `CATEGORY_IN_USE`).
  AppResult<Category> call(int id) {
    final category = _categories.findById(id);
    if (category == null) {
      return const Failure(
        AppFailure(CategoryFailureCodes.notFound, 'Categoria inexistente.'),
      );
    }
    if (_inUse(id)) {
      return const Failure(
        AppFailure(CategoryFailureCodes.inUse, 'Categoria em uso por tasks.'),
      );
    }
    _categories.deleteById(id);
    return Success(category);
  }

  bool _inUse(int id) => _tasks.findAll().any((task) => task.categoryId == id);
}
