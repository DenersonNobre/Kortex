/// Use case for toggling a visit checklist item.
///
/// SRP: flip a single checklist item state for a visit.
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

/// Input for toggling a checklist item.
typedef ToggleChecklistItemInput = ({int visitId, int index});

/// Toggles a checklist item.
class ToggleChecklistItemCommand
    implements IUseCase<ToggleChecklistItemInput, AppResult<Visit>> {
  /// Creates the use case over [visits].
  const ToggleChecklistItemCommand(this._visits);

  final IVisitRepository _visits;

  /// Flips the checklist item at [input].index for the visit.
  @override
  Future<AppResult<Visit>> call(ToggleChecklistItemInput input) async {
    final visit = await _visits.findVisitById(input.visitId);
    if (visit == null) {
      return const Failure(
        AppFailure(VisitFailureCodes.visitNotFound, 'Visita nao encontrada.'),
      );
    }
    return Success(await _visits.saveVisit(visit.toggleChecklist(input.index)));
  }
}
