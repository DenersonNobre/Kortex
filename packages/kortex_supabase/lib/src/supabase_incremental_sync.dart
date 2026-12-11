import 'package:kortex_core/kortex_core.dart' as k;

import 'supabase_failure_mapper.dart';
import 'supabase_postgrest_adapter.dart';

abstract interface class ISupabaseSyncCursorStore {
  Future<DateTime?> readCursor(String table);

  Future<void> saveCursor(String table, DateTime cursor);
}

/// The last applied position in the deterministic `(updatedAt, id)` ordering.
final class SupabaseSyncCursor {
  const SupabaseSyncCursor({required this.updatedAt, required this.id});

  final DateTime updatedAt;
  final String id;
}

/// Optional composite-cursor capability for incremental sync stores.
///
/// This separate interface keeps existing [ISupabaseSyncCursorStore]
/// implementations source-compatible. Legacy stores retain the inclusive
/// timestamp overlap and therefore require an idempotent `onRows` callback.
abstract interface class ISupabaseCompositeSyncCursorStore
    implements ISupabaseSyncCursorStore {
  Future<SupabaseSyncCursor?> readCompositeCursor(String table);

  Future<void> saveCompositeCursor(String table, SupabaseSyncCursor cursor);
}

final class InMemorySupabaseSyncCursorStore
    implements ISupabaseCompositeSyncCursorStore {
  final Map<String, DateTime> _cursors = <String, DateTime>{};
  final Map<String, SupabaseSyncCursor> _compositeCursors =
      <String, SupabaseSyncCursor>{};

  @override
  Future<DateTime?> readCursor(String table) async {
    return _compositeCursors[table]?.updatedAt ?? _cursors[table];
  }

  @override
  Future<void> saveCursor(String table, DateTime cursor) async {
    _cursors[table] = cursor;
    _compositeCursors.remove(table);
  }

  @override
  Future<SupabaseSyncCursor?> readCompositeCursor(String table) async {
    return _compositeCursors[table];
  }

  @override
  Future<void> saveCompositeCursor(
    String table,
    SupabaseSyncCursor cursor,
  ) async {
    _compositeCursors[table] = cursor;
    _cursors[table] = cursor.updatedAt;
  }
}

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
    try {
      final savedCursor = await _cursorStore.readCursor(table);
      final savedCompositeCursor = await _readCompositeCursor(table);
      final since =
          savedCompositeCursor?.updatedAt ??
          savedCursor ??
          fallbackSince ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

      var pulledCount = 0;
      var sawRows = false;
      var highWatermark = savedCompositeCursor;
      // Pages are not a database snapshot: concurrent writes may shift offsets,
      // so consumers must apply idempotent upserts and backdated writes require
      // a replay/full resync; normally updated rows are picked up next pull.
      final result = await _postgrest.fetchUpdatedSincePages(
        table: table,
        since: since,
        updatedAtColumn: updatedAtColumn,
        idColumn: idColumn,
        columns: columns,
        pageSize: pageSize,
        onPage: (rows) async {
          sawRows = true;
          final activeRows = <Map<String, dynamic>>[];
          for (final row in rows) {
            final cursor = _cursorFromRow(row, updatedAtColumn, idColumn);
            final previousHighWatermark = highWatermark;
            if (previousHighWatermark != null &&
                _compareCursors(cursor, previousHighWatermark) <= 0) {
              continue;
            }
            highWatermark = cursor;
            if (deletedAtColumn == null || row[deletedAtColumn] == null) {
              activeRows.add(row);
            }
          }
          if (activeRows.isNotEmpty) {
            await onRows(activeRows);
            pulledCount += activeRows.length;
          }
        },
      );

      switch (result) {
        case k.Failure(value: final failure):
          return k.Failure(failure);
        case k.Success():
          final newCursor = highWatermark?.updatedAt ?? since;
          final watermark = highWatermark;
          if (sawRows && watermark != null) {
            await _saveCompositeCursor(table, watermark);
          }
          return k.Success(
            SupabaseSyncReport(
              table: table,
              pulledCount: pulledCount,
              pushedCount: 0,
              newCursor: newCursor,
            ),
          );
      }
    } catch (error, stackTrace) {
      return k.Failure(
        SupabaseFailureMapper.map(error, stackTrace) ??
            k.UnexpectedFailure(
              error: error,
              stackTrace: stackTrace,
              message: 'Supabase sync [$table]: $error',
            ),
      );
    }
  }

  Future<k.IResult<int, k.IFailure>> push({
    required String table,
    required List<Map<String, dynamic>> pendingRows,
    String? onConflict,
  }) async {
    for (final row in pendingRows) {
      final result = await _postgrest.upsert(
        table: table,
        data: row,
        onConflict: onConflict,
      );
      if (result case k.Failure(value: final failure)) {
        return k.Failure(failure);
      }
    }
    return k.Success(pendingRows.length);
  }

  Future<SupabaseSyncCursor?> _readCompositeCursor(String table) {
    final store = _cursorStore;
    if (store is ISupabaseCompositeSyncCursorStore) {
      return store.readCompositeCursor(table);
    }
    return Future<SupabaseSyncCursor?>.value();
  }

  Future<void> _saveCompositeCursor(String table, SupabaseSyncCursor cursor) {
    final store = _cursorStore;
    if (store is ISupabaseCompositeSyncCursorStore) {
      return store.saveCompositeCursor(table, cursor);
    }
    return store.saveCursor(table, cursor.updatedAt);
  }

  SupabaseSyncCursor _cursorFromRow(
    Map<String, dynamic> row,
    String updatedAtColumn,
    String idColumn,
  ) {
    final rawUpdatedAt = row[updatedAtColumn];
    final parsed = switch (rawUpdatedAt) {
      DateTime value => value,
      String value => DateTime.tryParse(value),
      _ => null,
    };
    final rawId = row[idColumn];
    if (parsed == null || rawId == null) {
      throw FormatException(
        'Sync rows require valid $updatedAtColumn and $idColumn values',
      );
    }
    return SupabaseSyncCursor(updatedAt: parsed.toUtc(), id: rawId.toString());
  }

  int _compareCursors(SupabaseSyncCursor left, SupabaseSyncCursor right) {
    final timestampComparison = left.updatedAt.compareTo(right.updatedAt);
    if (timestampComparison != 0) return timestampComparison;
    return left.id.compareTo(right.id);
  }
}
