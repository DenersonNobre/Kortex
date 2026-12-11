// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart' as cf;
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

class _InMemoryCursorStore implements IFirebaseSyncCursorStore {
  final Map<String, DateTime> _cursors = {};

  @override
  Future<DateTime?> readCursor(String collection) async => _cursors[collection];

  @override
  Future<void> saveCursor(String collection, DateTime cursor) async {
    _cursors[collection] = cursor;
  }
}

class _FakeQueryDocumentSnapshot extends Fake
    implements cf.QueryDocumentSnapshot<Map<String, dynamic>> {
  _FakeQueryDocumentSnapshot(this._id, this._data);

  final String _id;
  final Map<String, dynamic> _data;

  @override
  String get id => _id;

  @override
  Map<String, dynamic> data() => Map<String, dynamic>.from(_data);
}

class _FakeQuerySnapshot extends Fake
    implements cf.QuerySnapshot<Map<String, dynamic>> {
  _FakeQuerySnapshot(this._docs);

  final List<cf.QueryDocumentSnapshot<Map<String, dynamic>>> _docs;

  @override
  List<cf.QueryDocumentSnapshot<Map<String, dynamic>>> get docs => _docs;
}

class _FakeQuery extends Fake implements cf.Query<Map<String, dynamic>> {
  _FakeQuery(this._store, this._field, this._since);

  final Map<String, Map<String, dynamic>> _store;
  final String _field;
  final String _since;

  @override
  Future<cf.QuerySnapshot<Map<String, dynamic>>> get([
    cf.GetOptions? options,
  ]) async {
    final docs = _store.entries
        .where((e) {
          final val = e.value[_field]?.toString();
          return val != null && val.compareTo(_since) >= 0;
        })
        .map((e) => _FakeQueryDocumentSnapshot(e.key, e.value))
        .toList();
    return _FakeQuerySnapshot(docs);
  }
}

class _FakeDocumentReference extends Fake
    implements cf.DocumentReference<Map<String, dynamic>> {
  _FakeDocumentReference(this._store, this._id);

  final Map<String, Map<String, dynamic>> _store;
  final String _id;

  @override
  Future<void> set(Map<String, dynamic> data, [cf.SetOptions? options]) async {
    _store[_id] = Map<String, dynamic>.from(data);
  }
}

class _FakeCollectionReference extends Fake
    implements cf.CollectionReference<Map<String, dynamic>> {
  _FakeCollectionReference(this._store);

  final Map<String, Map<String, dynamic>> _store;

  @override
  cf.DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeDocumentReference(_store, path ?? 'auto');

  @override
  cf.Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) {
    return _FakeQuery(
      _store,
      field.toString(),
      isGreaterThanOrEqualTo?.toString() ?? '',
    );
  }
}

class _FakeFirebaseFirestore extends Fake implements cf.FirebaseFirestore {
  final Map<String, Map<String, Map<String, dynamic>>> collections = {};

  @override
  cf.CollectionReference<Map<String, dynamic>> collection(
    String collectionPath,
  ) {
    final store = collections.putIfAbsent(collectionPath, () => {});
    return _FakeCollectionReference(store);
  }
}

void main() {
  group('FirebaseIncrementalSync', () {
    test('pull aplica linhas recebidas e atualiza cursor', () async {
      final fakeFirestore = _FakeFirebaseFirestore();
      fakeFirestore.collections['tasks'] = {
        '1': {'updated_at': '2026-03-01T10:00:00.000Z'},
        '2': {'updated_at': '2026-03-02T12:00:00.000Z'},
      };
      final adapter = FirestoreAdapter(fakeFirestore);
      final cursorStore = _InMemoryCursorStore();
      final sync = FirebaseIncrementalSync(adapter, cursorStore);

      final received = <Map<String, dynamic>>[];
      final result = await sync.pull(
        collection: 'tasks',
        onRows: (rows) async => received.addAll(rows),
      );

      expect(result, isA<Success<FirebaseSyncReport, IFailure>>());
      final report = (result as Success<FirebaseSyncReport, IFailure>).value;
      expect(report.pulledCount, 2);
      expect(report.newCursor, DateTime.utc(2026, 3, 2, 12));
      expect(received, hasLength(2));
      expect(
        await cursorStore.readCursor('tasks'),
        DateTime.utc(2026, 3, 2, 12),
      );
    });

    test('push envia linhas pendentes e retorna contagem', () async {
      final fakeFirestore = _FakeFirebaseFirestore();
      final adapter = FirestoreAdapter(fakeFirestore);
      final cursorStore = _InMemoryCursorStore();
      final sync = FirebaseIncrementalSync(adapter, cursorStore);

      final result = await sync.push(
        collection: 'tasks',
        pendingRows: [
          {'id': '10', 'title': 'A'},
          {'id': '11', 'title': 'B'},
        ],
      );

      expect(result, isA<Success<int, IFailure>>());
      expect((result as Success<int, IFailure>).value, 2);
      expect(fakeFirestore.collections['tasks']?.length, 2);
    });

    test('push falha quando id está ausente', () async {
      final fakeFirestore = _FakeFirebaseFirestore();
      final adapter = FirestoreAdapter(fakeFirestore);
      final cursorStore = _InMemoryCursorStore();
      final sync = FirebaseIncrementalSync(adapter, cursorStore);

      final result = await sync.push(
        collection: 'tasks',
        pendingRows: [
          {'title': 'Sem ID'},
        ],
      );

      expect(result, isA<Failure<int, IFailure>>());
    });
  });
}
