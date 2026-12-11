// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart' as cf;
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

/// One `where` call issued to the Firestore SDK.
final class _WhereCall {
  const _WhereCall(this.field, this.isEqualTo, this.isNull);

  final Object field;
  final Object? isEqualTo;
  final bool? isNull;
}

/// In-memory Firestore double that understands only the native query calls
/// (`where` and `limit`).
///
/// It records every call the adapter issues and applies those constraints
/// before answering `get()`. It never filters or pages on the caller's behalf,
/// so anything the datasource does not delegate shows up as a missing recorded
/// call and as documents transmitted beyond the requested window.
final class _FakeFirestore extends Fake implements cf.FirebaseFirestore {
  final Map<String, Map<String, Map<String, dynamic>>> collections = {};

  /// Every `where(field, isEqualTo:, isNull:)` received, in order.
  final List<_WhereCall> whereCalls = [];

  /// Every `limit` received, in order.
  final List<int> limitCalls = [];

  /// Documents handed out by collection reads, i.e. what Firestore transmits.
  int transmitted = 0;

  /// Collection reads issued through `Query.get()`.
  int collectionReads = 0;

  /// Document reads issued through `DocumentReference.get()`.
  int documentReads = 0;

  /// Writes issued through `set()` or `delete()`.
  int writes = 0;

  /// Error thrown by every operation when set.
  Object? error;

  @override
  cf.CollectionReference<Map<String, dynamic>> collection(
    String collectionPath,
  ) {
    final store = collections.putIfAbsent(collectionPath, () => {});
    return _FakeCollection(this, store);
  }

  void raiseIfNeeded() {
    final thrown = error;
    if (thrown != null) throw thrown;
  }
}

// ignore: must_be_immutable
class _FakeQuery extends Fake implements cf.Query<Map<String, dynamic>> {
  _FakeQuery(this._firestore, this._store, [this._predicates = const []]);

  final _FakeFirestore _firestore;
  final Map<String, Map<String, dynamic>> _store;
  final List<bool Function(String id, Map<String, dynamic> data)> _predicates;
  int? _limit;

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
    final call = _WhereCall(field, isEqualTo, isNull);
    _firestore.whereCalls.add(call);
    return _FakeQuery(_firestore, _store, [..._predicates, _matcher(call)]);
  }

  @override
  cf.Query<Map<String, dynamic>> limit(int limit) {
    _firestore.limitCalls.add(limit);
    return _FakeQuery(_firestore, _store, _predicates).._limit = limit;
  }

  @override
  Future<cf.QuerySnapshot<Map<String, dynamic>>> get([
    cf.GetOptions? options,
  ]) async {
    _firestore.collectionReads++;
    _firestore.raiseIfNeeded();
    var matching = _store.entries.where(
      (entry) =>
          _predicates.every((matches) => matches(entry.key, entry.value)),
    );
    final limit = _limit;
    if (limit != null) matching = matching.take(limit);
    final docs = matching
        .map((entry) => _FakeQueryDocumentSnapshot(entry.key, entry.value))
        .toList();
    _firestore.transmitted += docs.length;
    return _FakeQuerySnapshot(docs);
  }

  /// Mirrors how Firestore evaluates a recorded call.
  static bool Function(String id, Map<String, dynamic> data) _matcher(
    _WhereCall call,
  ) {
    if (call.isNull == true) {
      return (_, data) => data[call.field.toString()] == null;
    }
    if (call.field == cf.FieldPath.documentId) {
      return (id, _) => id == call.isEqualTo;
    }
    return (_, data) => data[call.field.toString()] == call.isEqualTo;
  }
}

// ignore: must_be_immutable
final class _FakeCollection extends _FakeQuery
    implements cf.CollectionReference<Map<String, dynamic>> {
  _FakeCollection(super._firestore, super._store);

  @override
  cf.DocumentReference<Map<String, dynamic>> doc([String? path]) {
    // The real SDK rejects an empty document path with an ArgumentError.
    if (path != null && path.isEmpty) {
      throw ArgumentError('A document path must be a non-empty string');
    }
    return _FakeDocumentReference(_firestore, _store, path ?? 'generated-id');
  }
}

final class _FakeDocumentReference extends Fake
    implements cf.DocumentReference<Map<String, dynamic>> {
  _FakeDocumentReference(this._firestore, this._store, this._id);

  final _FakeFirestore _firestore;
  final Map<String, Map<String, dynamic>> _store;
  final String _id;

  @override
  Future<void> set(Map<String, dynamic> data, [cf.SetOptions? options]) async {
    _firestore.writes++;
    _firestore.raiseIfNeeded();
    final existing = options?.merge == true ? _store[_id] : null;
    _store[_id] = <String, dynamic>{...?existing, ...data};
  }

  @override
  Future<cf.DocumentSnapshot<Map<String, dynamic>>> get([
    cf.GetOptions? options,
  ]) async {
    _firestore.documentReads++;
    _firestore.raiseIfNeeded();
    return _FakeDocumentSnapshot(_id, _store[_id]);
  }

  @override
  Future<void> delete() async {
    _firestore.writes++;
    _firestore.raiseIfNeeded();
    _store.remove(_id);
  }
}

final class _FakeQueryDocumentSnapshot extends Fake
    implements cf.QueryDocumentSnapshot<Map<String, dynamic>> {
  _FakeQueryDocumentSnapshot(this.id, this._data);

  @override
  final String id;

  final Map<String, dynamic> _data;

  @override
  Map<String, dynamic> data() => Map<String, dynamic>.from(_data);
}

final class _FakeDocumentSnapshot extends Fake
    implements cf.DocumentSnapshot<Map<String, dynamic>> {
  _FakeDocumentSnapshot(this.id, this._data);

  @override
  final String id;

  final Map<String, dynamic>? _data;

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() =>
      _data == null ? null : Map<String, dynamic>.from(_data);
}

final class _FakeQuerySnapshot extends Fake
    implements cf.QuerySnapshot<Map<String, dynamic>> {
  _FakeQuerySnapshot(this.docs);

  @override
  final List<cf.QueryDocumentSnapshot<Map<String, dynamic>>> docs;
}

final class _TestDataSource extends IFirestoreCrudDataSource {
  _TestDataSource(super.firestore, {required super.resource});
}

const _resource = 'users';

const _paginationCases =
    <
      ({
        String name,
        Paginate paginate,
        int? limit,
        int transmitted,
        List<String> ids,
      })
    >[
      (
        name: 'skip and take',
        paginate: Paginate(skip: 1, take: 1),
        limit: 2,
        transmitted: 2,
        ids: ['u2'],
      ),
      (
        name: 'take only',
        paginate: Paginate(take: 2),
        limit: 2,
        transmitted: 2,
        ids: ['u1', 'u2'],
      ),
      (
        name: 'the default page',
        paginate: Paginate(),
        limit: 15,
        transmitted: 3,
        ids: ['u1', 'u2', 'u3'],
      ),
      (
        name: 'a skip beyond the end',
        paginate: Paginate(skip: 5, take: 2),
        limit: 7,
        transmitted: 3,
        ids: [],
      ),
    ];

/// Ids of a successful `readAll`, failing the test with context otherwise.
List<String> _idsOf(IResult<List<Map<String, dynamic>>, IFailure> result) {
  expect(result.isSuccess, isTrue, reason: 'readAll should succeed');
  return result.getOrNull()!.map((row) => row['id'] as String).toList();
}

void main() {
  late _FakeFirestore firestore;
  late _TestDataSource dataSource;

  setUp(() {
    firestore = _FakeFirestore();
    firestore.collections[_resource] = {
      'u1': {'name': 'Alice', 'role': 'admin'},
      'u2': {'name': 'Bob', 'role': 'user'},
      'u3': {'name': 'Carol', 'role': 'user'},
    };
    dataSource = _TestDataSource(
      FirestoreAdapter(firestore),
      resource: _resource,
    );
  });

  group('adapter failure semantics', () {
    test(
      'every operation reports an adapter failure with its original cause',
      () async {
        firestore.error = cf.FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'Permission denied',
        );
        const key = KeyValue(key: 'id', value: 'u1');

        final results = <String, IFailure?>{
          'create': (await dataSource.create({'id': 'u1'})).getOrNullFailure(),
          'readAll': (await dataSource.readAll(null)).getOrNullFailure(),
          'readById': (await dataSource.readById(key)).getOrNullFailure(),
          'update': (await dataSource.update(key, {
            'name': 'X',
          })).getOrNullFailure(),
          'delete': (await dataSource.delete(key)).getOrNullFailure(),
        };

        for (final entry in results.entries) {
          final operation = entry.key;
          final failure = entry.value;
          expect(failure, isA<UnauthorizedFailure>(), reason: operation);
          expect(failure?.code, FailureCode.unauthorized, reason: operation);
          expect(
            failure?.message,
            'Firestore [$_resource]: Permission denied',
            reason: operation,
          );
          expect(
            failure?.originalError,
            isA<cf.FirebaseException>().having(
              (e) => e.code,
              'code',
              'permission-denied',
            ),
            reason: operation,
          );
        }
      },
    );

    test(
      'a typed failure keeps its type, code and cause inside the guard',
      () async {
        const failure = NotFoundFailure('Task not found', 't-42');

        final result = await dataSource.guard<void>(() async => throw failure);

        final received = result.getOrNullFailure();
        expect(received, same(failure));
        expect(received?.code, FailureCode.notFound);
        expect(received?.cause, 't-42');
      },
    );

    test('an unexpected error keeps its error and stack trace', () async {
      final error = StateError('boom');

      final result = await dataSource.guard<void>(() async => throw error);

      final failure = result.getOrNullFailure();
      expect(failure, isA<UnexpectedFailure>());
      expect((failure as UnexpectedFailure?)?.error, same(error));
      expect(failure?.stackTrace.toString(), isNotEmpty);
      expect(failure?.code, FailureCode.unexpected);
      expect(failure?.message, 'Firestore [$_resource]: Bad state: boom');
    });

    test(
      'a raw Firestore error is an infrastructure failure carrying it',
      () async {
        final error = cf.FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
          message: 'offline',
        );

        final result = await dataSource.guard<void>(() async => throw error);

        final failure = result.getOrNullFailure();
        expect(failure, isA<InfrastructureFailure>());
        expect(failure?.message, 'Firestore [$_resource]: offline');
        expect(failure?.originalError, same(error));
      },
    );

    test('guard still returns the value of a successful action', () async {
      final result = await dataSource.guard(() async => 42);

      expect(result.getOrNull(), 42);
    });
  });

  group('invalid input classification', () {
    test('create without a usable id is a ValidationFailure that never reaches Firestore', () async {
      for (final map in <Map<String, dynamic>>[
        {'name': 'NoId'},
        {'id': ''},
        {'id': null},
      ]) {
        final failure = (await dataSource.create(map)).getOrNullFailure();

        expect(failure, isA<ValidationFailure>(), reason: '$map');
        expect(failure?.code, FailureCode.validation, reason: '$map');
        expect(failure?.message, contains('"id"'), reason: '$map');
      }
      expect(firestore.writes, 0);
    });

    test(
      'an empty id is a ValidationFailure for update, delete and readById',
      () async {
        const empty = KeyValue(key: 'id', value: '');

        final failures = [
          (await dataSource.update(empty, {'name': 'X'})).getOrNullFailure(),
          (await dataSource.delete(empty)).getOrNullFailure(),
          (await dataSource.readById(empty)).getOrNullFailure(),
        ];

        for (final failure in failures) {
          expect(failure, isA<ValidationFailure>());
          expect(failure?.code, FailureCode.validation);
          expect(failure?.message, contains('"id"'));
        }
        expect(firestore.writes, 0);
        expect(firestore.documentReads, 0);
      },
    );
  });

  group('readAll native delegation', () {
    test('the filter is sent to Firestore as a native where', () async {
      final result = await dataSource.readAll(
        const Query(filter: Filter({'role': 'admin'})),
      );

      expect(_idsOf(result), ['u1']);
      expect(firestore.whereCalls, hasLength(1));
      expect(firestore.whereCalls.single.field, 'role');
      expect(firestore.whereCalls.single.isEqualTo, 'admin');
      expect(firestore.whereCalls.single.isNull, isNull);
    });

    test('a filter on id targets the Firestore document id', () async {
      final result = await dataSource.readAll(
        const Query(filter: Filter({'id': 'u2'})),
      );

      expect(_idsOf(result), ['u2']);
      expect(firestore.whereCalls, hasLength(1));
      expect(firestore.whereCalls.single.field, cf.FieldPath.documentId);
      expect(firestore.whereCalls.single.isEqualTo, 'u2');
    });

    test(
      'a null filter value is sent as isNull, never as a no-op isEqualTo',
      () async {
        final result = await dataSource.readAll(
          const Query(filter: Filter({'role': null})),
        );

        expect(result.isSuccess, isTrue);
        expect(firestore.whereCalls, hasLength(1));
        expect(firestore.whereCalls.single.isNull, isTrue);
        expect(firestore.whereCalls.single.isEqualTo, isNull);
      },
    );

    for (final testCase in _paginationCases) {
      test('pagination "${testCase.name}" is sent as a native limit', () async {
        final result = await dataSource.readAll(
          Query(paginate: testCase.paginate),
        );

        expect(_idsOf(result), testCase.ids);
        expect(firestore.limitCalls, [testCase.limit]);
        expect(firestore.transmitted, testCase.transmitted);
      });
    }

    test(
      'the filter is applied by Firestore before the native limit',
      () async {
        final result = await dataSource.readAll(
          const Query(
            filter: Filter({'role': 'user'}),
            paginate: Paginate(skip: 1, take: 1),
          ),
        );

        expect(_idsOf(result), ['u3']);
        expect(firestore.whereCalls.single.isEqualTo, 'user');
        expect(firestore.limitCalls, [2]);
        // The admin document never leaves Firestore.
        expect(firestore.transmitted, 2);
      },
    );

    test('take zero reads nothing', () async {
      expect(
        _idsOf(
          await dataSource.readAll(const Query(paginate: Paginate(take: 0))),
        ),
        isEmpty,
      );
      expect(
        _idsOf(
          await dataSource.readAll(
            const Query(paginate: Paginate(skip: 3, take: 0)),
          ),
        ),
        isEmpty,
      );
      expect(firestore.collectionReads, 0);
    });

    test('no filter and no pagination issue only the bare read', () async {
      expect(_idsOf(await dataSource.readAll(null)), ['u1', 'u2', 'u3']);
      expect(
        _idsOf(await dataSource.readAll(const Query(filter: Filter({})))),
        ['u1', 'u2', 'u3'],
      );

      expect(firestore.whereCalls, isEmpty);
      expect(firestore.limitCalls, isEmpty);
      expect(firestore.transmitted, 6);
    });

    test(
      'a negative skip or take keeps being ignored instead of being sent',
      () async {
        final result = await dataSource.readAll(
          const Query(paginate: Paginate(skip: -1, take: -1)),
        );

        expect(_idsOf(result), ['u1', 'u2', 'u3']);
        expect(firestore.limitCalls, isEmpty);
      },
    );
  });
}
