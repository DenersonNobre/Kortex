import 'package:kortex_core/kortex_core.dart' as k;

import 'supabase_postgrest_adapter.dart';

abstract interface class ISupabaseSyncCursorStore {
  Future<DateTime?> readCursor(String table);

  Future<void> saveCursor(String table, DateTime cursor);
}

final class InMemorySupabaseSyncCursorStore
    implements ISupabaseSyncCursorStore {
  final Map<String, DateTime> _cursors = <String, DateTime>{};

  @override
  Future<DateTime?> readCursor(String table) async => _cursors[table];

  @override
  Future<void> saveCursor(String table, DateTime cursor) async {
    _cursors[table] = cursor;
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

  Future<k.IResult<SupabaseSyncReport, String>> pull({
    required String table,
    required Future<void> Function(List<Map<String, dynamic>> rows) onRows,
    DateTime? fallbackSince,
    String updatedAtColumn = 'updated_at',
    String columns = '*',
    String? deletedAtColumn,
  }) async {
    final savedCursor = await _cursorStore.readCursor(table);
    final since =
        savedCursor ??
        fallbackSince ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    final result = await _postgrest.fetchUpdatedSince(
      table: table,
      since: since,
      updatedAtColumn: updatedAtColumn,
      columns: columns,
    );

    switch (result) {
      case k.Failure(value: final failure):
        return k.Failure(failure);
      case k.Success(:final value):
        if (value.isEmpty) {
          return k.Success(
            SupabaseSyncReport(
              table: table,
              pulledCount: 0,
              pushedCount: 0,
              newCursor: since,
            ),
          );
        }

        final activeRows = deletedAtColumn == null
            ? value
            : value
                  .where((row) => row[deletedAtColumn] == null)
                  .toList(growable: false);

        if (activeRows.isNotEmpty) {
          await onRows(activeRows);
        }
        final newCursor = _maxUpdatedAt(value, updatedAtColumn);
        await _cursorStore.saveCursor(table, newCursor);

        return k.Success(
          SupabaseSyncReport(
            table: table,
            pulledCount: activeRows.length,
            pushedCount: 0,
            newCursor: newCursor,
          ),
        );
    }
  }

  Future<k.IResult<int, String>> push({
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

  DateTime _maxUpdatedAt(
    List<Map<String, dynamic>> rows,
    String updatedAtColumn,
  ) {
    DateTime? max;
    for (final row in rows) {
      final raw = row[updatedAtColumn];
      final parsed = switch (raw) {
        DateTime dt => dt,
        String s => DateTime.tryParse(s),
        _ => null,
      };
      if (parsed == null) continue;
      final utc = parsed.toUtc();
      if (max == null || utc.isAfter(max)) {
        max = utc;
      }
    }
    return max ?? DateTime.now().toUtc();
  }
}
