/// Use case for listing visits with client join.
///
/// SRP: read visits and resolve client name and progress.
/// Does NOT: mutate state or validate input.
///
/// Patterns: `IUseCase` (query with join, no heavy entities).
/// Dependencies: visit and client ports (pure).
library;

import 'package:kortex_lib/kortex_lib.dart';

import '../../../clients/domain/client_repository.dart';
import '../../domain/visit_repository.dart';
import '../../domain/visit_status.dart';
import '../presentation/list_visits/dtos/visit_row.dart';

/// Input for listing visits: optional [status] and [day] filters.
typedef ListVisitsInput = ({EVisitStatus? status, DateTime? day});

/// Lists visits resolving client names; optional filters by status and day.
class ListVisitsUseCase implements IUseCase<ListVisitsInput, List<VisitRow>> {
  /// Creates the use case over [visits] and [clients].
  const ListVisitsUseCase(this._visits, this._clients);

  final IVisitRepository _visits;
  final IClientRepository _clients;

  @override
  Future<List<VisitRow>> call(ListVisitsInput input) async {
    final visits = await _visits.listVisits();
    final clients = await _clients.getAll();
    final clientNames = {for (final client in clients) client.id: client.name};
    final filtered = [
      for (final visit in visits)
        if (input.status == null || visit.status == input.status)
          if (input.day == null ||
              _sameDay(visit.scheduledAt.value, input.day!))
            visit,
    ];
    filtered.sort((a, b) => a.scheduledAt.value.compareTo(b.scheduledAt.value));
    return [
      for (final visit in filtered)
        VisitRow(
          id: visit.id,
          title: visit.title.value,
          status: visit.status.wire,
          clientName: clientNames[visit.clientId] ?? 'Cliente removido',
          technicianName: visit.technicianName,
          progress: visit.progress,
          scheduledAt: visit.scheduledAt.value,
        ),
    ];
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
