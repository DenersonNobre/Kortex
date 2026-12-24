/// Use case for starting a scheduled technical visit.
///
/// SRP: transition a scheduled visit to in-progress.
/// Does NOT: read data for the UI or own presentation decisions.
///
/// Patterns: `IUseCase` with invariant guards and `IResult`.
/// Dependencies: visit port and domain (pure).
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../domain/visit.dart';
import '../../domain/visit_failures.dart';
import '../../domain/visit_repository.dart';
import '../../domain/visit_status.dart';

/// Starts a scheduled visit.
class StartVisitUseCase implements IUseCase<int, AppResult<Visit>> {
  /// Creates the use case over [visits].
  const StartVisitUseCase(this._visits);

  final IVisitRepository _visits;

  /// Marks the visit as in progress.
  @override
  Future<AppResult<Visit>> call(int visitId) async {
    final visit = await _visits.findVisitById(visitId);
    if (visit == null) {
      return const Failure(
        AppFailure(VisitFailureCodes.visitNotFound, 'Visita nao encontrada.'),
      );
    }
    if (!visit.status.canStart) {
      return const Failure(
        AppFailure(
          VisitFailureCodes.visitAlreadyStarted,
          'Visita ja iniciada.',
        ),
      );
    }
    return Success(
      await _visits.saveVisit(visit.withStatus(EVisitStatus.inProgress)),
    );
  }
}
