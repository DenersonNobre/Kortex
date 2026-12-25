/// Use case for scheduling a technical visit.
///
/// SRP: validate and persist a new visit assigned to the current session user.
/// Does NOT: read data for the UI or own presentation decisions.
///
/// Patterns: `IUseCase` with invariant guards and `IResult`.
/// Dependencies: visit/client ports, session provider, and domain (pure).
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../../clients/domain/client_failures.dart';
import '../../../clients/domain/client_repository.dart';
import '../../../session/domain/session.dart';
import '../../domain/entities/checklist_item.dart';
import '../../domain/value_objects/scheduled_at.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';

/// Input for scheduling a visit.
typedef ScheduleVisitInput = ({
  String title,
  int clientId,
  DateTime scheduledAt,
  List<ChecklistItem> checklist,
  String notes,
});

/// Schedules a visit for an existing client, assigned to the session user.
class ScheduleVisitCommand
    implements IUseCase<ScheduleVisitInput, AppResult<Visit>> {
  /// Creates the use case over [visits] and [clients].
  ///
  /// The responsible technician comes from [session]. [now] is injectable to
  /// keep the domain deterministic in tests.
  ScheduleVisitCommand(
    this._visits,
    this._clients,
    this._session, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final IVisitRepository _visits;
  final IClientRepository _clients;
  final ISessionProvider _session;
  final DateTime Function() _now;

  /// Schedules the visit; fails when the client does not exist or the date is
  /// in the past.
  @override
  Future<AppResult<Visit>> call(ScheduleVisitInput input) async {
    final scheduled = ScheduledAt.create(input.scheduledAt, now: _now());
    if (scheduled is Failure<ScheduledAt, AppFailure>) {
      return Failure<Visit, AppFailure>(
        AppFailure(scheduled.code, scheduled.message),
      );
    }
    final draft = Visit.draft(
      title: input.title,
      clientId: input.clientId,
      technicianName: _session.currentUser.name,
      scheduledAt: (scheduled as Success<ScheduledAt, AppFailure>).value,
      checklist: input.checklist,
      notes: input.notes,
    );
    if (draft is Failure<Visit, AppFailure>) {
      return draft;
    }
    if (await _clients.getById(input.clientId) == null) {
      return const Failure(
        AppFailure(ClientFailureCodes.notFound, 'Cliente nao encontrado.'),
      );
    }
    return Success(
      await _visits.saveVisit((draft as Success<Visit, AppFailure>).value),
    );
  }
}
