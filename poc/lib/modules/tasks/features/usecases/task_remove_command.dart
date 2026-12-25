/// Mutação de remoção de task (`RemoveTaskCommand`).
///
/// SRP: remover por `id` devolvendo a removida.
/// NÃO faz: validar texto nem tocar em categorias.
///
/// Patterns: Command com `IResult` (falha esperada sem exceção).
/// Dependências: port de tasks + contrato de falha (puro).
library;

import 'package:poc/core/core.dart';

import '../../domain/failures/task_failures.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/entities/task.dart';

/// Remove por `id` e devolve a removida.
class TaskRemoveCommand {
  /// Cria o command sobre [tasks].
  const TaskRemoveCommand(this._tasks);

  final ITaskRepository _tasks;

  /// Remove ou `Fail` (`TASK_NOT_FOUND`).
  AppResult<Task> call(int id) {
    final task = _tasks.findById(id);
    if (task == null) {
      return const Failure(
        AppFailure(TaskFailureCodes.notFound, 'Task inexistente.'),
      );
    }
    _tasks.deleteById(id);
    return Success(task);
  }
}
