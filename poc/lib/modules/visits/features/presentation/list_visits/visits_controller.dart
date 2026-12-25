/// Reactive controller for the visits list.
///
/// SRP: expose the visits list (async, with `KortexAsyncState`) and the status
/// filter. Does NOT: own UI, navigation, business rules, or visit mutations.
///
/// Patterns: `IKortexController` + `KortexResource` (concurrent load).
/// Dependencies: `kortex` + visits feature layer.
library;

import 'package:kortex_lib/kortex_lib.dart';
import 'package:poc/core/core.dart';

import '../../../domain/value_objects/visit_status.dart';
import '../../dtos/visit_row.dart';
import 'visits_list_usecases.dart';

/// Controller for the visits list and filter.
class VisitsController extends IKortexController with KortexErrorMixin {
  /// Registers the resource and signals in the `disposeBag`.
  VisitsController(this._useCases) {
    LogManager.scope('Lifecycle').debug('$runtimeType criado');
    visits = autoDispose(
      kortexResource<List<VisitRow>>(
        () =>
            _useCases.listVisits(status: _statusFromWire(statusFilter.peek())),
        immediate: false,
      ),
    );
    autoDispose(statusFilter);
  }

  final VisitsListUseCases _useCases;

  /// Visits list with client, technician and progress.
  late final KortexResource<List<VisitRow>> visits;

  /// Active status filter (`''` = all), hydrated via `kortex_persist`.
  final KortexPersistedSignal<String> statusFilter =
      kortexPersistedSignal<String>(
        key: 'visits_status_filter',
        initialValue: '',
        storage: KortexMemoryStorage(),
        encode: (v) => v,
        decode: (raw) => raw,
      );

  /// Reloads the visits list.
  Future<void> refresh() => visits.refresh();

  /// Applies the status [wire] filter and reloads.
  Future<void> applyStatusFilter(String wire) async {
    statusFilter.value = wire;
    await refresh();
  }

  /// Clears the error message (after showing it in a `SnackBar`).
  void clearError() {
    error.value = '';
  }

  static EVisitStatus? _statusFromWire(String wire) {
    if (wire.isEmpty) return null;
    final parsed = EVisitStatus.parse(wire);
    return parsed is Success<EVisitStatus, AppFailure> ? parsed.value : null;
  }
}
