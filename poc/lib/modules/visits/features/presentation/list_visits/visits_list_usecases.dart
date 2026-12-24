/// Facade of use cases consumed by the visits list screen.
///
/// SRP: group visit listing/filtering into a single injectable contract for
/// the list controller. Does NOT: own business rules (use cases), mutations,
/// nor I/O.
///
/// Patterns: Use-case facade (CQRS without mediator).
/// Dependencies: use cases + ports (pure).
library;

import '../../../../clients/domain/client_repository.dart';
import '../../../domain/visit_repository.dart';
import '../../../domain/visit_status.dart';
import '../../usecases/list_visits_usecase.dart';
import 'visit_row.dart';

/// Visit read operations consumed by the visits list controller.
class VisitsListUseCases {
  /// Builds the facade over [visits] and [clients].
  VisitsListUseCases({
    required IVisitRepository visits,
    required IClientRepository clients,
  }) : _list = ListVisitsUseCase(visits, clients);

  final ListVisitsUseCase _list;

  /// Lists visits with client, technician and progress.
  Future<List<VisitRow>> listVisits({EVisitStatus? status, DateTime? day}) =>
      _list((status: status, day: day));
}
