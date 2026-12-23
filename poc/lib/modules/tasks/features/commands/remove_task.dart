/// Mutação de remoção de task (`RemoveTaskCommand`).
///
/// SRP: remover por `id` devolvendo a removida.
/// NÃO faz: validar texto nem tocar em categorias.
///
/// Patterns: Command com `IResult` (falha esperada sem exceção).
/// Dependências: port de tasks + contrato de falha (puro).
library;

import '../../../../core/result.dart';
import '../../domain/task.dart';
import '../../domain/task_failures.dart';
import '../../domain/task_repository.dart';

/// Remove por `id` e devolve a removida.
class RemoveTaskCommand {
  /// Cria o command sobre [tasks].
  const RemoveTaskCommand(this._tasks);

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
