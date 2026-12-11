import 'package:kortex_core/kortex_core.dart' as k;

import 'firebase_failure_mapper.dart';
import 'firestore_adapter.dart';

/// Alias legado para [k.ISyncCursorStore].
typedef IFirebaseSyncCursorStore = k.ISyncCursorStore;

/// Alias legado para [k.InMemorySyncCursorStore].
typedef InMemoryFirebaseSyncCursorStore = k.InMemorySyncCursorStore;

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
    String idField = FirestoreAdapter.idField,
    String? deletedAtField,
  }) async {
    final result = await _engine(idField: idField).pull(
      resource: collection,
      onRows: onRows,
      fallbackSince: fallbackSince,
      updatedAtField: updatedAtField,
      idField: idField,
      deletedAtField: deletedAtField,
      mappers: const [FirebaseFailureMapper.map],
    );
    return result.mapSuccess(
      (r) => FirebaseSyncReport(
        collection: r.resource,
        pulledCount: r.pulledCount,
        pushedCount: r.pushedCount,
        newCursor: r.newCursor,
      ),
    );
  }

  Future<k.IResult<int, k.IFailure>> push({
    required String collection,
    required List<Map<String, dynamic>> pendingRows,
    String idField = FirestoreAdapter.idField,
    bool merge = true,
  }) {
    return _engine(idField: idField, merge: merge).push(
      resource: collection,
      pendingRows: pendingRows,
      mappers: const [FirebaseFailureMapper.map],
    );
  }

  k.KortexIncrementalSync _engine({
    String idField = FirestoreAdapter.idField,
    bool merge = true,
  }) {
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
          }) async {
            final result = await _firestore.fetchUpdatedSince(
              collection: resource,
              since: since,
              updatedAtField: updatedAtField,
            );
            switch (result) {
              case k.Failure(:final value):
                return k.Failure(value);
              case k.Success(:final value):
                if (value.isNotEmpty) {
                  await onPage(value);
                }
                return k.Success(value.length);
            }
          },
      upsertRow: ({required resource, required row}) {
        final id = row[idField]?.toString();
        if (id == null || id.isEmpty) {
          return Future.value(
            k.Failure(
              k.ValidationFailure('Field "$idField" is missing or empty.'),
            ),
          );
        }
        return _firestore.upsert(
          collection: resource,
          id: id,
          data: row,
          merge: merge,
        );
      },
    );
  }
}
