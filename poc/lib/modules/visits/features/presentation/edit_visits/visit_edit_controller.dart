/// Reactive controller for visit creation, editing and status transitions.
///
/// SRP: own the form/state and actions that mutate visits (schedule, start,
/// complete, toggle checklist) and expose the clients needed by the form.
/// Does NOT: own list/filter state, UI, navigation, or business rules (use
/// cases).
///
/// Patterns: `IKortexController` + `KortexErrorMixin` + `kortexField`.
/// Dependencies: `kortex` + visits feature layer.
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../../../clients/domain/client.dart';
import '../../../domain/entities/checklist_item.dart';
import '../../../domain/entities/visit.dart';
import 'visit_edit_usecases.dart';

/// Controller for visit mutation flows (create/status/checklist).
class VisitEditController extends IKortexController with KortexErrorMixin {
  /// Registers signals and the title field in the `disposeBag`.
  VisitEditController(this._useCases, {this.onChanged}) {
    LogManager.scope('Lifecycle').debug('$runtimeType criado');
    startCommand = autoDispose(
      kortexCommand<int, AppResult<Visit>>(_useCases.startVisit),
    );
    autoDispose(titleField);
    autoDispose(clients);
  }

  final VisitEditUseCases _useCases;

  /// Callback invoked after a successful mutation so the list can refresh.
  final Future<void> Function()? onChanged;

  /// Reactive title field for the scheduling form.
  final titleField = ''.kortexField().required('Título obrigatório');

  /// Command that starts a visit (double-click guard).
  late final KortexCommand<int, AppResult<Visit>> startCommand;

  /// Clients available for the scheduling form.
  final KortexSignal<List<Client>> clients = KortexSignal(const []);

  /// Logged technician name: every created visit is assigned to this user.
  String get technicianName => _useCases.currentUser.name;

  /// Loads clients for the scheduling form.
  Future<void> loadClients() async {
    try {
      clients.value = await _useCases.listClients();
    } catch (_) {
      // Infrastructure errors are surfaced by the list resource; the form
      // must not duplicate the warning.
    }
  }

  /// Schedules a visit for [clientId] (or the first registered client).
  ///
  /// The responsible technician is the session user.
  Future<bool> scheduleVisit(
    String title, {
    int? clientId,
    DateTime? scheduledAt,
  }) async {
    titleField.value = title;
    final targetClient = clientId ?? _firstClientId();

    if (targetClient == null) {
      publishError('Cadastre um cliente antes de agendar.');
      return false;
    }

    final result = await _useCases.scheduleVisit(
      title: title,
      clientId: targetClient,
      scheduledAt: scheduledAt ?? DateTime.now().add(const Duration(days: 1)),
      checklist: _defaultChecklist(),
    );

    if (result is Failure<Visit, AppFailure>) {
      publishError(result.message);
      return false;
    }

    error.value = '';
    await _notifyChanged();
    return true;
  }

  int? _firstClientId() {
    final current = clients.peek();
    return current.isEmpty ? null : current.first.id;
  }

  /// Default checklist applied to every new visit (POC).
  List<ChecklistItem> _defaultChecklist() => [
    for (final label in _defaultChecklistLabels)
      if (ChecklistItem.create(description: label)
          case Success<ChecklistItem, AppFailure>(:final value))
        value,
  ];

  static const _defaultChecklistLabels = [
    'Conferir equipamento',
    'Testar conexao',
    'Registrar atendimento',
  ];

  /// Starts [visitId].
  Future<bool> startVisit(int visitId) async {
    final result = await startCommand.execute(visitId);

    if (result == null) {
      publishError('Nao foi possivel iniciar a visita.');
      return false;
    }

    if (result is Failure<Visit, AppFailure>) {
      publishError(result.message);
      return false;
    }

    error.value = '';
    await _notifyChanged();
    return true;
  }

  /// Completes [visitId].
  Future<bool> completeVisit(int visitId) async {
    final result = await _useCases.completeVisit(visitId);

    if (result is Failure<Visit, AppFailure>) {
      publishError(result.message);
      return false;
    }

    error.value = '';
    await _notifyChanged();
    return true;
  }

  /// Toggles checklist item [index] of [visitId].
  Future<bool> toggleChecklistItem(int visitId, int index) async {
    final result = await _useCases.toggleChecklistItem(visitId, index);

    if (result is Failure<Visit, AppFailure>) {
      publishError(result.message);
      return false;
    }

    error.value = '';
    await _notifyChanged();
    return true;
  }

  Future<void> _notifyChanged() async {
    final callback = onChanged;
    if (callback != null) {
      await callback();
    }
  }
}
