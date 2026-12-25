/// Use case for completing an in-progress technical visit.
///
/// SRP: complete a visit and mark its whole checklist as done.
/// Does NOT: read data for the UI or own presentation decisions.
///
/// Patterns: `IUseCase` with invariant guards and `IResult`.
/// Dependencies: visit port and domain (pure).
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../domain/entities/visit.dart';
import '../../domain/failures/visit_failures.dart';
import '../../domain/repositories/visit_repository.dart';
import '../../domain/value_objects/visit_status.dart';

/// Completes an in-progress visit.
class CompleteVisitCommand implements IUseCase<int, AppResult<Visit>> {
  /// Creates the use case over [visits].
  const CompleteVisitCommand(this._visits);

  final IVisitRepository _visits;

  /// Completes the visit and marks every checklist item as done.
  @override
  Future<AppResult<Visit>> call(int visitId) async {
    final visit = await _visits.findVisitById(visitId);
    if (visit == null) {
      return const Failure(
        AppFailure(VisitFailureCodes.visitNotFound, 'Visita nao encontrada.'),
      );
    }
    if (!visit.status.canComplete) {
      return const Failure(
        AppFailure(
          VisitFailureCodes.visitNotInProgress,
          'Visita nao esta em andamento.',
        ),
      );
    }
    final completed = visit.completeChecklist().withStatus(
      EVisitStatus.completed,
    );
    return Success(await _visits.saveVisit(completed));
  }
}
