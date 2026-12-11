// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart' as cf;
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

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

class _FakeDocumentSnapshot extends Fake
    implements cf.DocumentSnapshot<Map<String, dynamic>> {
  _FakeDocumentSnapshot(this._id, this._data);

  final String _id;
  final Map<String, dynamic>? _data;

  @override
  String get id => _id;

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() =>
      _data == null ? null : Map<String, dynamic>.from(_data);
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
  _FakeDocumentReference(this._store, this._id, this._shouldThrow);

  final Map<String, Map<String, dynamic>> _store;
  final String _id;
  final bool Function() _shouldThrow;

  @override
  Future<cf.DocumentSnapshot<Map<String, dynamic>>> get([
    cf.GetOptions? options,
  ]) async {
    if (_shouldThrow()) {
      throw cf.FirebaseException(plugin: 'cloud_firestore', message: 'Erro');
    }
    return _FakeDocumentSnapshot(_id, _store[_id]);
  }

  @override
  Future<void> set(Map<String, dynamic> data, [cf.SetOptions? options]) async {
    if (_shouldThrow()) {
      throw cf.FirebaseException(plugin: 'cloud_firestore', message: 'Erro');
    }
    _store[_id] = Map<String, dynamic>.from(data);
  }

  @override
  Future<void> delete() async {
    if (_shouldThrow()) {
      throw cf.FirebaseException(plugin: 'cloud_firestore', message: 'Erro');
    }
    _store.remove(_id);
  }
}

class _FakeCollectionReference extends Fake
    implements cf.CollectionReference<Map<String, dynamic>> {
  _FakeCollectionReference(this._store, this._shouldThrow);

  final Map<String, Map<String, dynamic>> _store;
  final bool Function() _shouldThrow;

  @override
  cf.DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeDocumentReference(_store, path ?? 'auto', _shouldThrow);

  @override
  Future<cf.QuerySnapshot<Map<String, dynamic>>> get([
    cf.GetOptions? options,
  ]) async {
    if (_shouldThrow()) {
      throw cf.FirebaseException(plugin: 'cloud_firestore', message: 'Erro');
    }
    final docs = _store.entries
        .map((e) => _FakeQueryDocumentSnapshot(e.key, e.value))
        .toList();
    return _FakeQuerySnapshot(docs);
  }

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
  bool throwFirebaseError = false;

  @override
  cf.CollectionReference<Map<String, dynamic>> collection(
    String collectionPath,
  ) {
    final store = collections.putIfAbsent(collectionPath, () => {});
    return _FakeCollectionReference(store, () => throwFirebaseError);
  }
}

void main() {
  group('FirestoreAdapter', () {
    test('upsert, fetchById, fetchAll e deleteById funcionam', () async {
      final firestore = _FakeFirebaseFirestore();
      final adapter = FirestoreAdapter(firestore);

      final upserted = await adapter.upsert(
        collection: 'tasks',
        id: 't1',
        data: {'title': 'Estudar', 'updated_at': '2026-01-01T10:00:00Z'},
      );
      expect(upserted, isA<Success<Map<String, dynamic>, IFailure>>());

      final fetched = await adapter.fetchById(collection: 'tasks', id: 't1');
      expect(
        (fetched as Success<Map<String, dynamic>?, IFailure>).value?['id'],
        't1',
      );

      final all = await adapter.fetchAll(collection: 'tasks');
      expect(
        (all as Success<List<Map<String, dynamic>>, IFailure>).value,
        hasLength(1),
      );

      final deleted = await adapter.deleteById(collection: 'tasks', id: 't1');
      expect(deleted, isA<Success<void, IFailure>>());

      final afterDelete = await adapter.fetchById(
        collection: 'tasks',
        id: 't1',
      );
      expect(
        (afterDelete as Success<Map<String, dynamic>?, IFailure>).value,
        isNull,
      );
    });

    test('fetchUpdatedSince filtra por updated_at', () async {
      final firestore = _FakeFirebaseFirestore();
      final adapter = FirestoreAdapter(firestore);

      await adapter.upsert(
        collection: 'tasks',
        id: 'old',
        data: {'updated_at': '2026-01-01T00:00:00.000Z'},
      );
      await adapter.upsert(
        collection: 'tasks',
        id: 'new',
        data: {'updated_at': '2026-02-01T00:00:00.000Z'},
      );

      final result = await adapter.fetchUpdatedSince(
        collection: 'tasks',
        since: DateTime.utc(2026, 1, 15),
      );
      final rows =
          (result as Success<List<Map<String, dynamic>>, IFailure>).value;
      expect(rows, hasLength(1));
      expect(rows.first['id'], 'new');
    });

    test('retorna Failure quando FirebaseException ocorre', () async {
      final firestore = _FakeFirebaseFirestore()..throwFirebaseError = true;
      final adapter = FirestoreAdapter(firestore);

      final result = await adapter.fetchAll(collection: 'tasks');
      expect(result, isA<Failure<List<Map<String, dynamic>>, IFailure>>());
      expect(
        (result as Failure<List<Map<String, dynamic>>, IFailure>).value.message,
        contains('Erro'),
      );
    });
  });
}
