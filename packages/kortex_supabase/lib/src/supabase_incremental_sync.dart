import 'package:kortex_core/kortex_core.dart' as k;

import 'supabase_failure_mapper.dart';
import 'supabase_postgrest_adapter.dart';

/// Alias legado para [k.ISyncCursorStore].
typedef ISupabaseSyncCursorStore = k.ISyncCursorStore;

/// Alias legado para [k.SyncCursor].
typedef SupabaseSyncCursor = k.SyncCursor;

/// Alias legado para [k.ICompositeSyncCursorStore].
typedef ISupabaseCompositeSyncCursorStore = k.ICompositeSyncCursorStore;

/// Alias legado para [k.InMemorySyncCursorStore].
typedef InMemorySupabaseSyncCursorStore = k.InMemorySyncCursorStore;

final class SupabaseSyncReport {
  const SupabaseSyncReport({
    required this.table,
    required this.pulledCount,
    required this.pushedCount,
    required this.newCursor,
  });

  final String table;
  final int pulledCount;
  final int pushedCount;
  final DateTime newCursor;
}

final class SupabaseIncrementalSync {
  const SupabaseIncrementalSync(this._postgrest, this._cursorStore);

  final SupabasePostgrestAdapter _postgrest;
  final ISupabaseSyncCursorStore _cursorStore;

  Future<k.IResult<SupabaseSyncReport, k.IFailure>> pull({
    required String table,
    required Future<void> Function(List<Map<String, dynamic>> rows) onRows,
    DateTime? fallbackSince,
    String updatedAtColumn = 'updated_at',
    String idColumn = 'id',
    String columns = '*',
    String? deletedAtColumn,
    int pageSize = SupabasePostgrestAdapter.defaultPageSize,
  }) async {
    final engine = _engine(columns: columns);
    final result = await engine.pull(
      resource: table,
      onRows: onRows,
      fallbackSince: fallbackSince,
      updatedAtField: updatedAtColumn,
      idField: idColumn,
      deletedAtField: deletedAtColumn,
      pageSize: pageSize,
      mappers: const [SupabaseFailureMapper.map],
    );
    return result.mapSuccess(
      (r) => SupabaseSyncReport(
        table: r.resource,
        pulledCount: r.pulledCount,
        pushedCount: r.pushedCount,
        newCursor: r.newCursor,
      ),
    );
  }

  Future<k.IResult<int, k.IFailure>> push({
    required String table,
    required List<Map<String, dynamic>> pendingRows,
    String? onConflict,
  }) {
    return _engine(onConflict: onConflict).push(
      resource: table,
      pendingRows: pendingRows,
      mappers: const [SupabaseFailureMapper.map],
    );
  }

  k.KortexIncrementalSync _engine({String columns = '*', String? onConflict}) {
    return k.KortexIncrementalSync(
      cursorStore: _cursorStore,
      fetchPages:
          ({
            required resource,
            required since,
            required updatedAtField,
            required idField,
            required pageSize,
            required onPage,
          }) {
            return _postgrest.fetchUpdatedSincePages(
              table: resource,
              since: since,
              updatedAtColumn: updatedAtField,
              idColumn: idField,
              columns: columns,
              pageSize: pageSize,
              onPage: onPage,
            );
          },
      upsertRow: ({required resource, required row}) {
        return _postgrest.upsert(
          table: resource,
          data: row,
          onConflict: onConflict,
        );
      },
    );
  }
}
