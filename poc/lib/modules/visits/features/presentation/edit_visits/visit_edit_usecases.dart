/// Facade of use cases consumed by the visit edit flow.
///
/// SRP: group visit scheduling, status transitions and checklist mutations,
/// plus the data required by the form, into a single injectable contract for
/// the edit controller. Does NOT: own business rules (use cases) nor I/O.
///
/// Patterns: Use-case facade (CQRS without mediator).
/// Dependencies: use cases + ports (pure).
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../../../session/domain/session.dart';
import '../../../../clients/domain/.index.dart';
import '../../../domain/.index.dart';
import '../../usecases/.index.dart';

/// Visit mutation operations consumed by the visit edit controller.
class VisitEditUseCases implements IKortexUseCases {
  /// Builds the facade over [visits], [clients], and [session].
  VisitEditUseCases({
    required IVisitRepository visits,
    required IClientRepository clients,
    required ISessionProvider session,
    DateTime Function()? now,
  }) : _session = session,
       _schedule = ScheduleVisitUseCase(visits, clients, session, now: now),
       _listClients = ListAvailableClientsUseCase(clients),
       _toggle = ToggleChecklistItemUseCase(visits),
       _complete = CompleteVisitUseCase(visits),
       _start = StartVisitUseCase(visits);

  final ISessionProvider _session;
  final ListAvailableClientsUseCase _listClients;
  final ScheduleVisitUseCase _schedule;
  final StartVisitUseCase _start;
  final CompleteVisitUseCase _complete;
  final ToggleChecklistItemUseCase _toggle;

  /// Session user (technician responsible for created visits).
  SessionUser get currentUser => _session.currentUser;

  /// Lists clients available for the scheduling form.
  Future<List<Client>> listClients() => _listClients(null);

  /// Starts a scheduled visit.
  Future<AppResult<Visit>> startVisit(int visitId) => _start(visitId);

  /// Completes an in-progress visit.
  Future<AppResult<Visit>> completeVisit(int visitId) => _complete(visitId);

  /// Toggles a checklist item.
  Future<AppResult<Visit>> toggleChecklistItem(int visitId, int index) =>
      _toggle((visitId: visitId, index: index));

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
}
