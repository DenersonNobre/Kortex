import 'package:kortex_core/kortex_core.dart' as k;

import 'firestore_adapter.dart';

abstract interface class IFirebaseSyncCursorStore {
  Future<DateTime?> readCursor(String collection);

  Future<void> saveCursor(String collection, DateTime cursor);
}

final class InMemoryFirebaseSyncCursorStore
    implements IFirebaseSyncCursorStore {
  final Map<String, DateTime> _cursors = <String, DateTime>{};

  @override
  Future<DateTime?> readCursor(String collection) async => _cursors[collection];

  @override
  Future<void> saveCursor(String collection, DateTime cursor) async {
    _cursors[collection] = cursor;
  }
}

final class FirebaseSyncReport {
  const FirebaseSyncReport({
    required this.collection,
    required this.pulledCount,
    required this.pushedCount,
    required this.newCursor,
  });

  final String collection;
  final int pulledCount;
  final int pushedCount;
  final DateTime newCursor;
}

final class FirebaseIncrementalSync {
  const FirebaseIncrementalSync(this._firestore, this._cursorStore);

  final FirestoreAdapter _firestore;
  final IFirebaseSyncCursorStore _cursorStore;

  Future<k.IResult<FirebaseSyncReport, k.IFailure>> pull({
    required String collection,
    required Future<void> Function(List<Map<String, dynamic>> rows) onRows,
    DateTime? fallbackSince,
    String updatedAtField = 'updated_at',
  }) async {
    final savedCursor = await _cursorStore.readCursor(collection);
    final since =
        savedCursor ??
        fallbackSince ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    final result = await _firestore.fetchUpdatedSince(
      collection: collection,
      since: since,
      updatedAtField: updatedAtField,
    );

    switch (result) {
      case k.Failure(value: final failure):
        return k.Failure(failure);
      case k.Success(:final value):
        if (value.isEmpty) {
          return k.Success(
            FirebaseSyncReport(
              collection: collection,
              pulledCount: 0,
              pushedCount: 0,
              newCursor: since,
            ),
          );
        }

        await onRows(value);
        final newCursor = _maxUpdatedAt(value, updatedAtField);
        await _cursorStore.saveCursor(collection, newCursor);

        return k.Success(
          FirebaseSyncReport(
            collection: collection,
            pulledCount: value.length,
            pushedCount: 0,
            newCursor: newCursor,
          ),
        );
    }
  }

  Future<k.IResult<int, k.IFailure>> push({
    required String collection,
    required List<Map<String, dynamic>> pendingRows,
    String idField = 'id',
    bool merge = true,
  }) async {
    for (final row in pendingRows) {
      final id = row[idField]?.toString();
      if (id == null || id.isEmpty) {
        return k.Failure(
          k.ValidationFailure('Field "$idField" is missing or empty.'),
        );
      }
      final result = await _firestore.upsert(
        collection: collection,
        id: id,
        data: row,
        merge: merge,
      );
      if (result case k.Failure(value: final failure)) {
        return k.Failure(failure);
      }
    }
    return k.Success(pendingRows.length);
  }

  DateTime _maxUpdatedAt(
    List<Map<String, dynamic>> rows,
    String updatedAtField,
  ) {
    DateTime? max;
    for (final row in rows) {
      final raw = row[updatedAtField];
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
