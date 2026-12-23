import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart' as k;
import 'package:kortex_supabase/kortex_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class _InMemoryCursorStore implements ISupabaseSyncCursorStore {
  final Map<String, DateTime> cursors = {};
  int saveCalls = 0;

  @override
  Future<DateTime?> readCursor(String table) async => cursors[table];

  @override
  Future<void> saveCursor(String table, DateTime cursor) async {
    saveCalls++;
    cursors[table] = cursor;
  }
}

final class _FakePostgrestTransformBuilder<T> extends Fake
    implements PostgrestTransformBuilder<T> {
  _FakePostgrestTransformBuilder(
    this._result, [
    this._error,
    this._singleResult,
  ]);

  final T _result;
  final Object? _error;
  final Map<String, dynamic>? _singleResult;

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    return _FakePostgrestTransformBuilder<PostgrestMap>(
      _singleResult ?? const {},
      _error,
    );
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) {
    if (_error != null) {
      return Future<T>.error(_error).then(onValue, onError: onError);
    }
    return Future<T>.value(_result).then(onValue, onError: onError);
  }
}

/// Minimal paged builder: records no ordering but slices by range/limit so the
/// adapter's pagination loop terminates on an empty page.
// ignore: must_be_immutable
final class _FakePostgrestPagedListBuilder extends Fake
    implements PostgrestTransformBuilder<PostgrestList> {
  _FakePostgrestPagedListBuilder(this._rows, this._error, {this.orFilter});

  final List<Map<String, dynamic>> _rows;
  final Object? _error;
  final String? orFilter;
  int _from = 0;
  int? _limit;
  int _to = -1;
  bool _rangeSet = false;

  @override
  PostgrestTransformBuilder<PostgrestList> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> limit(
    int count, {
    String? referencedTable,
  }) {
    _limit = count;
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> range(
    int from,
    int to, {
    String? referencedTable,
  }) {
    _from = from;
    _to = to;
    _rangeSet = true;
    return this;
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) {
    final error = _error;
    if (error != null) {
      return Future<PostgrestList>.error(error).then(onValue, onError: onError);
    }
    // Keyset follow-up page: this minimal fake has no row-level keyset filter,
    // so return empty to terminate pagination after the first delivered page.
    if (orFilter != null) {
      return Future<PostgrestList>.value(const <Map<String, dynamic>>[])
          .then(onValue, onError: onError);
    }
    final start = _from.clamp(0, _rows.length);
    final endExclusive = _rangeSet
        ? (_to + 1).clamp(start, _rows.length)
        : (start + (_limit ?? _rows.length)).clamp(start, _rows.length);
    final page = _rows.sublist(start, endExclusive);
    return Future<PostgrestList>.value(page).then(onValue, onError: onError);
  }
}

// ignore: must_be_immutable
final class _FakePostgrestFilterBuilder<T> extends Fake
    implements PostgrestFilterBuilder<T> {
  _FakePostgrestFilterBuilder({
    this._listResult,
    this._singleResult,
    this._error,
    this._onGte,
  });

  final T? _listResult;
  final Map<String, dynamic>? _singleResult;
  final Object? _error;
  final void Function(String column, Object value)? _onGte;
  String? _orFilter;

  @override
  PostgrestFilterBuilder<T> gte(String column, Object value) {
    _onGte?.call(column, value);
    return this;
  }

  @override
  PostgrestFilterBuilder<T> or(String filters, {String? referencedTable}) {
    _orFilter = filters;
    return this;
  }

  @override
  PostgrestTransformBuilder<T> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    return _FakePostgrestPagedListBuilder(
      List<Map<String, dynamic>>.from((_listResult as List?) ?? const []),
      _error,
      orFilter: _orFilter,
    ) as PostgrestTransformBuilder<T>;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> select([String columns = '*']) {
    return _FakePostgrestTransformBuilder<PostgrestList>(
      (_listResult as PostgrestList?) ?? const [],
      _error,
      _singleResult,
    );
  }

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    return _FakePostgrestTransformBuilder<PostgrestMap>(
      _singleResult ?? const {},
      _error,
    );
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) {
    if (_error != null) {
      return Future<T>.error(_error).then(onValue, onError: onError);
    }
    return Future<T>.value(_listResult as T).then(onValue, onError: onError);
  }
}

final class _FakeSupabaseQueryBuilder extends Fake
    implements SupabaseQueryBuilder {
  _FakeSupabaseQueryBuilder({
    this.rows = const [],
    this.fetchError,
    this.upsertErrorsByIndex = const {},
    this.onGte,
    this.onUpsert,
  });

  final List<Map<String, dynamic>> rows;
  final Object? fetchError;
  final Map<int, Object> upsertErrorsByIndex;
  final void Function(String column, Object value)? onGte;
  final void Function(Map<String, dynamic> data, String? onConflict)? onUpsert;
  final List<int> _upsertIndex = [0];

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    return _FakePostgrestFilterBuilder<PostgrestList>(
      listResult: rows,
      error: fetchError,
      onGte: onGte,
    );
  }

  @override
  PostgrestFilterBuilder<dynamic> upsert(
    Object values, {
    String? onConflict,
    bool ignoreDuplicates = false,
    bool defaultToNull = true,
  }) {
    final data = Map<String, dynamic>.from(values as Map);
    onUpsert?.call(data, onConflict);
    final error = upsertErrorsByIndex[_upsertIndex[0]++];
    return _FakePostgrestFilterBuilder<dynamic>(
      singleResult: data,
      error: error,
    );
  }
}

final class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient(this._builder);

  final _FakeSupabaseQueryBuilder _builder;

  @override
  SupabaseQueryBuilder from(String table) => _builder;
}

void main() {
  group('SupabaseIncrementalSync.pull', () {
    test('uses saved cursor, calls onRows, and saves max updated_at', () async {
      final saved = DateTime.utc(2026, 1, 1, 10, 0, 0);
      final cursorStore = _InMemoryCursorStore()..cursors['tasks'] = saved;
      Object? capturedSince;
      final builder = _FakeSupabaseQueryBuilder(
        rows: [
          {'id': '1', 'updated_at': '2026-01-01T11:00:00.000Z'},
          {'id': '2', 'updated_at': '2026-01-01T12:30:00.000Z'},
        ],
        onGte: (_, value) => capturedSince = value,
      );
      final sync = SupabaseIncrementalSync(
        SupabasePostgrestAdapter(_FakeSupabaseClient(builder)),
        cursorStore,
      );

      final received = <Map<String, dynamic>>[];
      final result = await sync.pull(
        table: 'tasks',
        onRows: (rows) async => received.addAll(rows),
      );

      expect(capturedSince, saved.toIso8601String());
      expect(received, hasLength(2));
      expect(result, isA<k.Success<SupabaseSyncReport, k.IFailure>>());
      final report =
          (result as k.Success<SupabaseSyncReport, k.IFailure>).value;
      expect(report.table, 'tasks');
      expect(report.pulledCount, 2);
      expect(report.pushedCount, 0);
      expect(report.newCursor, DateTime.utc(2026, 1, 1, 12, 30, 0));
      expect(cursorStore.cursors['tasks'], DateTime.utc(2026, 1, 1, 12, 30, 0));
      expect(cursorStore.saveCalls, 1);
    });

    test('uses fallbackSince or epoch 0 when no cursor is saved', () async {
      final cursorStore = _InMemoryCursorStore();
      Object? capturedSince;
      final builder = _FakeSupabaseQueryBuilder(
        rows: [
          {'id': '1', 'updated_at': '2026-02-01T08:00:00.000Z'},
        ],
        onGte: (_, value) => capturedSince = value,
      );
      final sync = SupabaseIncrementalSync(
        SupabasePostgrestAdapter(_FakeSupabaseClient(builder)),
        cursorStore,
      );

      final result = await sync.pull(table: 'tasks', onRows: (_) async {});

      expect(
        capturedSince,
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toIso8601String(),
      );
      expect(result, isA<k.Success<SupabaseSyncReport, k.IFailure>>());
      expect(cursorStore.saveCalls, 1);
    });

    test('does not call onRows or saveCursor when rows are empty', () async {
      final saved = DateTime.utc(2026, 1, 1);
      final cursorStore = _InMemoryCursorStore()..cursors['tasks'] = saved;
      final builder = _FakeSupabaseQueryBuilder(rows: const []);
      final sync = SupabaseIncrementalSync(
        SupabasePostgrestAdapter(_FakeSupabaseClient(builder)),
        cursorStore,
      );

      var onRowsCalled = false;
      final result = await sync.pull(
        table: 'tasks',
        onRows: (_) async => onRowsCalled = true,
      );

      expect(onRowsCalled, isFalse);
      expect(cursorStore.saveCalls, 0);
      final report =
          (result as k.Success<SupabaseSyncReport, k.IFailure>).value;
      expect(report.pulledCount, 0);
      expect(report.newCursor, saved);
    });

    test(
      'propagates Failure without calling onRows or saving cursor',
      () async {
        final saved = DateTime.utc(2026, 1, 1);
        final cursorStore = _InMemoryCursorStore()..cursors['tasks'] = saved;
        final builder = _FakeSupabaseQueryBuilder(
          fetchError: const PostgrestException(message: 'network error'),
        );
        final sync = SupabaseIncrementalSync(
          SupabasePostgrestAdapter(_FakeSupabaseClient(builder)),
          cursorStore,
        );

        var onRowsCalled = false;
        final result = await sync.pull(
          table: 'tasks',
          onRows: (_) async => onRowsCalled = true,
        );

        expect(onRowsCalled, isFalse);
        expect(cursorStore.saveCalls, 0);
        expect(result, isA<k.Failure<SupabaseSyncReport, k.IFailure>>());
        expect(
          (result as k.Failure<SupabaseSyncReport, k.IFailure>).value.message,
          contains('network error'),
        );
      },
    );
  });

  group('SupabaseIncrementalSync.push', () {
    test('returns Success(0) for empty pendingRows', () async {
      final sync = SupabaseIncrementalSync(
        SupabasePostgrestAdapter(
          _FakeSupabaseClient(_FakeSupabaseQueryBuilder()),
        ),
        _InMemoryCursorStore(),
      );

      final result = await sync.push(table: 'tasks', pendingRows: const []);

      expect(result, isA<k.Success<int, k.IFailure>>());
      expect((result as k.Success<int, k.IFailure>).value, 0);
    });

    test('upserts all rows and returns Success(count)', () async {
      final upserted = <Map<String, dynamic>>[];
      final builder = _FakeSupabaseQueryBuilder(
        onUpsert: (data, _) => upserted.add(data),
      );
      final sync = SupabaseIncrementalSync(
        SupabasePostgrestAdapter(_FakeSupabaseClient(builder)),
        _InMemoryCursorStore(),
      );

      final result = await sync.push(
        table: 'tasks',
        pendingRows: const [
          {'id': '1', 'title': 'A'},
          {'id': '2', 'title': 'B'},
        ],
        onConflict: 'id',
      );

      expect(upserted, hasLength(2));
      expect(result, isA<k.Success<int, k.IFailure>>());
      expect((result as k.Success<int, k.IFailure>).value, 2);
    });

    test(
      'stops and returns Failure immediately on first upsert error',
      () async {
        final upserted = <Map<String, dynamic>>[];
        final builder = _FakeSupabaseQueryBuilder(
          upsertErrorsByIndex: {
            1: const PostgrestException(message: 'conflict'),
          },
          onUpsert: (data, _) => upserted.add(data),
        );
        final sync = SupabaseIncrementalSync(
          SupabasePostgrestAdapter(_FakeSupabaseClient(builder)),
          _InMemoryCursorStore(),
        );

        final result = await sync.push(
          table: 'tasks',
          pendingRows: const [
            {'id': '1'},
            {'id': '2'},
            {'id': '3'},
          ],
        );

        expect(upserted, hasLength(2));
        expect(result, isA<k.Failure<int, k.IFailure>>());
        expect(
          (result as k.Failure<int, k.IFailure>).value.message,
          contains('conflict'),
        );
      },
    );
  });

  group('InMemorySupabaseSyncCursorStore', () {
    test(
      'returns null initially and persists saved cursor per table',
      () async {
        final store = InMemorySupabaseSyncCursorStore();
        expect(await store.readCursor('tasks'), isNull);

        final cursor = DateTime.utc(2026, 5, 1, 10, 30);
        await store.saveCursor('tasks', cursor);

        expect(await store.readCursor('tasks'), equals(cursor));
        expect(await store.readCursor('notes'), isNull);
      },
    );
  });

  group('SupabaseIncrementalSync.pull with deletedAtColumn', () {
    test('filters out soft-deleted rows while advancing cursor', () async {
      final store = InMemorySupabaseSyncCursorStore();
      final builder = _FakeSupabaseQueryBuilder(
        rows: [
          {'id': '1', 'updated_at': '2026-01-01T10:00:00Z', 'deleted_at': null},
          {
            'id': '2',
            'updated_at': '2026-01-01T12:00:00Z',
            'deleted_at': '2026-01-01T12:00:00Z',
          },
        ],
      );
      final sync = SupabaseIncrementalSync(
        SupabasePostgrestAdapter(_FakeSupabaseClient(builder)),
        store,
      );

      final delivered = <Map<String, dynamic>>[];
      final result = await sync.pull(
        table: 'tasks',
        deletedAtColumn: 'deleted_at',
        onRows: (rows) async => delivered.addAll(rows),
      );

      expect(result, isA<k.Success<SupabaseSyncReport, k.IFailure>>());
      final report =
          (result as k.Success<SupabaseSyncReport, k.IFailure>).value;
      expect(report.pulledCount, 1);
      expect(report.newCursor, DateTime.utc(2026, 1, 1, 12, 0, 0));
      expect(delivered, hasLength(1));
      expect(delivered.first['id'], '1');
      expect(
        await store.readCursor('tasks'),
        DateTime.utc(2026, 1, 1, 12, 0, 0),
      );
    });
  });
}
