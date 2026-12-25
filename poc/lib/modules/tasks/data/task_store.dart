/// Adapter em memória de `ITaskRepository` (teste e POC).
///
/// SRP: implementar o contrato do port com `Map` + sequência monotônica.
/// NÃO faz: I/O, concorrência entre isolates nem migração de schema.
///
/// Patterns: Adapter + Test Double natural (o próprio adapter serve de
/// fake nos testes de commands e usecases).
/// Dependências: domínio + `dart:core` (puro).
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../domain/entities/task.dart';
import '../domain/repositories/task_repository.dart';

/// Repositório volátil com ids sequenciais a partir de 1.
class TaskStore implements ITaskRepository, IKortexRepository {
  final Map<int, Task> _store = {};
  var _sequence = 0;

  @override
  List<Task> findAll() {
    final tasks = List.of(_store.values);
    tasks.sort((a, b) => a.id.compareTo(b.id));
    return tasks;
  }

  @override
  Task? findById(int id) => _store[id];

  @override
  Task save(Task task) {
    if (task.id == 0) {
      return _insert(task);
    }
    _store[task.id] = task;
    return task;
  }

  @override
  void deleteById(int id) {
    _store.remove(id);
  }

  Task _insert(Task task) {
    final created = Task(
      id: ++_sequence,
      title: task.title,
      done: task.done,
      categoryId: task.categoryId,
    );
    _store[created.id] = created;
    return created;
  }
}
