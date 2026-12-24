/// Facade of use cases consumed by the visits list screen.
///
/// SRP: group visit listing, scheduling and status transitions into a single
/// injectable contract for the view. Does NOT: own business rules (use cases)
/// nor I/O.
///
/// Patterns: Use-case facade (CQRS without mediator).
/// Dependencies: use cases + ports (pure).
library;

import 'package:poc/core/core.dart';

import '../../../../session/session.dart';
import '../../../../clients/domain/client.dart';
import '../../../../clients/domain/client_repository.dart';
import '../../../domain/checklist_item.dart';
import '../../../domain/visit.dart';
import '../../../domain/visit_repository.dart';
import '../../../domain/visit_status.dart';
import '../../usecases/complete_visit_usecase.dart';
import '../../usecases/list_available_clients_usecase.dart';
import '../../usecases/list_visits_usecase.dart';
import '../../usecases/schedule_visit_usecase.dart';
import '../../usecases/start_visit_usecase.dart';
import '../../usecases/toggle_checklist_item_usecase.dart';
import 'visit_row.dart';

/// Visit operations consumed by the visits list controller.
class VisitsListUseCases {
  /// Builds the facade over [visits], [clients], and [session].
  VisitsListUseCases({
    required IVisitRepository visits,
    required IClientRepository clients,
    required ISessionProvider session,
    DateTime Function()? now,
  }) : _session = session,
       _list = ListVisitsUseCase(visits, clients),
       _listClients = ListAvailableClientsUseCase(clients),
       _schedule = ScheduleVisitUseCase(visits, clients, session, now: now),
       _start = StartVisitUseCase(visits),
       _complete = CompleteVisitUseCase(visits),
       _toggle = ToggleChecklistItemUseCase(visits);

  final ISessionProvider _session;
  final ListVisitsUseCase _list;
  final ListAvailableClientsUseCase _listClients;
  final ScheduleVisitUseCase _schedule;
  final StartVisitUseCase _start;
  final CompleteVisitUseCase _complete;
  final ToggleChecklistItemUseCase _toggle;

  /// Session user (technician responsible for created visits).
  SessionUser get currentUser => _session.currentUser;

  /// Lists visits with client, technician and progress.
  Future<List<VisitRow>> listVisits({EVisitStatus? status, DateTime? day}) =>
      _list((status: status, day: day));

  /// Lists clients (used by the scheduling form).
  Future<List<Client>> listClients() => _listClients(null);

  /// Schedules a visit in the session user's name.
  Future<AppResult<Visit>> scheduleVisit({
    required String title,
    required int clientId,
    required DateTime scheduledAt,
    List<ChecklistItem> checklist = const [],
    String notes = '',
  }) => _schedule((
    title: title,
    clientId: clientId,
    scheduledAt: scheduledAt,
    checklist: checklist,
    notes: notes,
  ));

  /// Starts a scheduled visit.
  Future<AppResult<Visit>> startVisit(int visitId) => _start(visitId);

  /// Completes an in-progress visit.
  Future<AppResult<Visit>> completeVisit(int visitId) => _complete(visitId);

  /// Toggles a checklist item.
  Future<AppResult<Visit>> toggleChecklistItem(int visitId, int index) =>
      _toggle((visitId: visitId, index: index));
}
