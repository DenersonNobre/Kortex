/// Facade of use cases consumed by the agenda screen.
///
/// SRP: expose visit listing for the agenda calendar (by day and full month).
/// Does NOT: own business rules (use cases) nor I/O.
///
/// Patterns: Use-case facade (CQRS without mediator).
/// Dependencies: use case + ports (pure).
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../../../../clients/domain/client_repository.dart';
import '../../../domain/repositories/visit_repository.dart';
import '../../usecases/list_visits_query.dart';
import '../../dtos/visit_row.dart';

/// Visit read operations consumed by the agenda controller.
class AgendaUseCases implements IKortexUseCases {
  /// Builds the facade over [visits] and [clients].
  AgendaUseCases({
    required IVisitRepository visits,
    required IClientRepository clients,
  }) : _listVisits = ListVisitsQuery(visits, clients);

  final ListVisitsQuery _listVisits;

  /// Lists visits; when [day] is provided, returns only that day's visits.
  Future<List<VisitRow>> listVisits({DateTime? day}) =>
      _listVisits((status: null, day: day));
}
