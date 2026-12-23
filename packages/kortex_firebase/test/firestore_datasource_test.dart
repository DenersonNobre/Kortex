// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' as cf hide Filter;
import 'package:cloud_firestore/cloud_firestore.dart' hide Filter, Query;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

final class _FakeUser implements User {
  _FakeUser(this._uid);

  final String _uid;

  @override
  String get uid => _uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeFirebaseAuth implements FirebaseAuth {
  final StreamController<User?> _controller =
      StreamController<User?>.broadcast();

  void emitUser(User? user) => _controller.add(user);

  Future<void> dispose() => _controller.close();

  @override
  Stream<User?> authStateChanges() => _controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeQueryDocumentSnapshot
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _FakeQueryDocumentSnapshot(this._id, this._data);

  final String _id;
  final Map<String, dynamic> _data;

  @override
  String get id => _id;

  @override
  bool get exists => true;

  @override
  Map<String, dynamic> data() => Map<String, dynamic>.from(_data);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeDocumentSnapshot
    implements DocumentSnapshot<Map<String, dynamic>> {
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

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  _FakeQuerySnapshot(this._docs);

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> _docs;

  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => _docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeDocumentReference
    implements DocumentReference<Map<String, dynamic>> {
  _FakeDocumentReference(this._store, this._id);

  final Map<String, Map<String, dynamic>> _store;
  final String _id;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    if (options?.merge == true && _store.containsKey(_id)) {
      _store[_id] = <String, dynamic>{..._store[_id]!, ...data};
    } else {
      _store[_id] = Map<String, dynamic>.from(data);
    }
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    return _FakeDocumentSnapshot(_id, _store[_id]);
  }

  @override
  Future<void> delete() async {
    _store.remove(_id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeQuery implements cf.Query<Map<String, dynamic>> {
  _FakeQuery(
    this._store, [
    List<bool Function(String, Map<String, dynamic>)>? predicates,
    this._limit,
    this._orderByField,
    this._startAfterValues,
  ]) : _predicates = predicates ?? const [];

  final Map<String, Map<String, dynamic>> _store;
  final List<bool Function(String, Map<String, dynamic>)> _predicates;
  final int? _limit;
  final Object? _orderByField;
  final List<Object?>? _startAfterValues;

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
    bool predicate(String id, Map<String, dynamic> data) {
      if (isNull == true) return data[field.toString()] == null;
      if (field == FieldPath.documentId) return id == isEqualTo;
      return data[field.toString()] == isEqualTo;
    }

    return _FakeQuery(
      _store,
      [..._predicates, predicate],
      _limit,
      _orderByField,
      _startAfterValues,
    );
  }

  @override
  cf.Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
    Object? startAfter,
    Object? startAt,
    Object? endBefore,
    Object? endAt,
  }) {
    return _FakeQuery(_store, _predicates, _limit, field, _startAfterValues);
  }

  @override
  cf.Query<Map<String, dynamic>> startAfter(Iterable<Object?> values) {
    return _FakeQuery(
      _store,
      _predicates,
      _limit,
      _orderByField,
      values.toList(growable: false),
    );
  }

  @override
  cf.Query<Map<String, dynamic>> limit(int limit) =>
      _FakeQuery(_store, _predicates, limit, _orderByField, _startAfterValues);

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    var entries = _store.entries.where(
      (e) => _predicates.every((p) => p(e.key, e.value)),
    );
    final ordered = entries.toList();
    if (_orderByField == FieldPath.documentId) {
      ordered.sort((a, b) => a.key.compareTo(b.key));
    }
    var filtered = ordered;
    final startAfter = _startAfterValues;
    if (startAfter != null && startAfter.isNotEmpty) {
      final afterId = startAfter.first?.toString();
      if (afterId != null) {
        filtered = ordered.where((e) => e.key.compareTo(afterId) > 0).toList();
      }
    }
    final limit = _limit;
    final limited = limit != null ? filtered.take(limit) : filtered;
    final docs = limited
        .map((e) => _FakeQueryDocumentSnapshot(e.key, e.value))
        .toList(growable: false);
    return _FakeQuerySnapshot(docs);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeCollectionReference extends _FakeQuery
    implements CollectionReference<Map<String, dynamic>> {
  // ignore: use_super_parameters
  _FakeCollectionReference(Map<String, Map<String, dynamic>> store)
    : super(store);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    return _FakeDocumentReference(_store, path ?? '');
  }
}

final class _FakeFirebaseFirestore implements FirebaseFirestore {
  final Map<String, Map<String, Map<String, dynamic>>> _collections =
      <String, Map<String, Map<String, dynamic>>>{};

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    final store = _collections.putIfAbsent(
      collectionPath,
      () => <String, Map<String, dynamic>>{},
    );
    return _FakeCollectionReference(store);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _TestFirestoreCrudDataSource extends IFirestoreCrudDataSource {
  _TestFirestoreCrudDataSource(super.firestore, {required super.resource});
}

void main() {
  group('IFirestoreCrudDataSource', () {
    late _FakeFirebaseFirestore fakeFirestore;
    late _TestFirestoreCrudDataSource dataSource;

    setUp(() {
      fakeFirestore = _FakeFirebaseFirestore();
      dataSource = _TestFirestoreCrudDataSource(
        FirestoreAdapter(fakeFirestore),
        resource: 'users',
      );
    });

    test(
      'create, readById, readAll, update and delete work end-to-end',
      () async {
        final createResult = await dataSource.create({
          'id': 'u1',
          'name': 'Alice',
          'role': 'admin',
        });
        expect(createResult.isSuccess, isTrue);

        final readOne = await dataSource.readById(
          const KeyValue(key: 'id', value: 'u1'),
        );
        expect(readOne.isSuccess, isTrue);
        expect(readOne.getOrNull()?['name'], 'Alice');

        final createSecond = await dataSource.create({
          'id': 'u2',
          'name': 'Bob',
          'role': 'user',
        });
        expect(createSecond.isSuccess, isTrue);

        final all = await dataSource.readAll(null);
        expect(all.isSuccess, isTrue);
        expect(all.getOrNull()?.length, 2);

        final filtered = await dataSource.readAll(
          const Query(filter: Filter({'role': 'admin'})),
        );
        expect(filtered.isSuccess, isTrue);
        expect(filtered.getOrNull()?.length, 1);
        expect(filtered.getOrNull()?.first['id'], 'u1');

        final paginated = await dataSource.readAll(
          const Query(paginate: Paginate(skip: 1, take: 1)),
        );
        expect(paginated.isSuccess, isTrue);
        expect(paginated.getOrNull()?.length, 1);
        expect(paginated.getOrNull()?.first['id'], 'u2');

        final updated = await dataSource.update(
          const KeyValue(key: 'id', value: 'u1'),
          {'name': 'Alice Updated'},
        );
        expect(updated.isSuccess, isTrue);

        final readUpdated = await dataSource.readById(
          const KeyValue(key: 'id', value: 'u1'),
        );
        expect(readUpdated.getOrNull()?['name'], 'Alice Updated');
        expect(readUpdated.getOrNull()?['role'], 'admin');

        final deleted = await dataSource.delete(
          const KeyValue(key: 'id', value: 'u1'),
        );
        expect(deleted.isSuccess, isTrue);

        final afterDelete = await dataSource.readById(
          const KeyValue(key: 'id', value: 'u1'),
        );
        expect(afterDelete.isSuccess, isTrue);
        expect(afterDelete.getOrNull(), isNull);
      },
    );

    test(
      'create fails with InfrastructureFailure when id is missing',
      () async {
        final result = await dataSource.create({'name': 'NoId'});
        expect(result.isFailure, isTrue);
      },
    );

    test('readAll uses opaque cursor for startAfter pagination', () async {
      await dataSource.create({'id': 'u1', 'name': 'Alice'});
      await dataSource.create({'id': 'u2', 'name': 'Bob'});
      await dataSource.create({'id': 'u3', 'name': 'Carol'});

      final page = await dataSource.readAll(
        const Query(paginate: Paginate(take: 1, cursor: 'u1')),
      );

      expect(page.isSuccess, isTrue);
      expect(page.getOrNull()?.map((row) => row['id']), ['u2']);
    });

    test('readAll rejects unsupported cursor type', () async {
      await dataSource.create({'id': 'u1', 'name': 'Alice'});
      await dataSource.create({'id': 'u2', 'name': 'Bob'});

      final page = await dataSource.readAll(
        const Query(paginate: Paginate(take: 1, skip: 1, cursor: '')),
      );

      expect(page.isFailure, isTrue);
    });

    test('readAll ignores skip when cursor is active', () async {
      await dataSource.create({'id': 'u1', 'name': 'Alice'});
      await dataSource.create({'id': 'u2', 'name': 'Bob'});
      await dataSource.create({'id': 'u3', 'name': 'Carol'});

      final page = await dataSource.readAll(
        const Query(paginate: Paginate(take: 1, skip: 5, cursor: 'u1')),
      );

      expect(page.isSuccess, isTrue);
      expect(page.getOrNull()?.map((row) => row['id']), ['u2']);
    });
  });

  group('FirebaseAuthAdapter.onAuthStateChanged', () {
    test('maps authStateChanges to uid or null', () async {
      final fakeAuth = _FakeFirebaseAuth();
      final adapter = FirebaseAuthAdapter(fakeAuth);

      final events = <String?>[];
      final sub = adapter.onAuthStateChanged.listen(events.add);

      fakeAuth.emitUser(_FakeUser('uid-123'));
      fakeAuth.emitUser(null);
      fakeAuth.emitUser(_FakeUser('uid-456'));

      await Future<void>.delayed(Duration.zero);
      expect(events, ['uid-123', null, 'uid-456']);

      await sub.cancel();
      await fakeAuth.dispose();
    });
  });

  group('InMemoryFirebaseSyncCursorStore', () {
    test('reads null initially and stores cursors per collection', () async {
      final store = InMemoryFirebaseSyncCursorStore();
      final t1 = DateTime.utc(2026, 1, 1, 10);
      final t2 = DateTime.utc(2026, 1, 2, 12);

      expect(await store.readCursor('orders'), isNull);

      await store.saveCursor('orders', t1);
      await store.saveCursor('items', t2);

      expect(await store.readCursor('orders'), t1);
      expect(await store.readCursor('items'), t2);

      await store.saveCursor('orders', t2);
      expect(await store.readCursor('orders'), t2);
    });
  });
}
