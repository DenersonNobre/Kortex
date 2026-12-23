import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart' as k;
import 'package:kortex_supabase/kortex_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class _FakePostgrestTransformBuilder<T> extends Fake
    implements PostgrestTransformBuilder<T> {
  _FakePostgrestTransformBuilder(this._result, [this._error]);

  final T _result;
  final Object? _error;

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

// ignore: must_be_immutable
final class _FakePostgrestFilterBuilder<T> extends Fake
    implements PostgrestFilterBuilder<T> {
  _FakePostgrestFilterBuilder({
    this._listResult,
    this._singleResult,
    this._error,
    this._onFilter,
  });

  final T? _listResult;
  final Map<String, dynamic>? _singleResult;
  final Object? _error;
  final void Function(String column, Object value)? _onFilter;
  String? _orFilter;

  @override
  PostgrestFilterBuilder<T> eq(String column, Object value) {
    _onFilter?.call(column, value);
    return this;
  }

  @override
  PostgrestFilterBuilder<T> gte(String column, Object value) {
    _onFilter?.call(column, value);
    return this;
  }

  @override
  PostgrestFilterBuilder<T> or(String filters, {String? referencedTable}) {
    _orFilter = filters;
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> select([String columns = '*']) {
    return _FakePostgrestTransformBuilder<PostgrestList>(
      (_listResult as PostgrestList?) ?? const [],
      _error,
    );
  }

  @override
  PostgrestTransformBuilder<PostgrestMap?> maybeSingle() {
    return _FakePostgrestTransformBuilder<PostgrestMap?>(_singleResult, _error);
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
  }) => this;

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
    final err = _error;
    if (err != null) {
      return Future<PostgrestList>.error(err).then(onValue, onError: onError);
    }
    if (orFilter != null) {
      return Future<PostgrestList>.value(const <Map<String, dynamic>>[])
          .then(onValue, onError: onError);
    }
    final start = _from.clamp(0, _rows.length);
    final endExclusive = _rangeSet
        ? (_to + 1).clamp(start, _rows.length)
        : (start + (_limit ?? _rows.length)).clamp(start, _rows.length);
    return Future<PostgrestList>.value(_rows.sublist(start, endExclusive))
        .then(onValue, onError: onError);
  }
}

final class _FakePostgrestListTransformBuilder extends Fake
    implements PostgrestTransformBuilder<PostgrestList> {
  _FakePostgrestListTransformBuilder(this._singleResult, [this._error]);

  final Map<String, dynamic>? _singleResult;
  final Object? _error;

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    return _FakePostgrestTransformBuilder<PostgrestMap>(
      _singleResult ?? const {},
      _error,
    );
  }
}

final class _FakeUpsertFilterBuilder extends Fake
    implements PostgrestFilterBuilder<dynamic> {
  _FakeUpsertFilterBuilder(this._singleResult, [this._error]);

  final Map<String, dynamic>? _singleResult;
  final Object? _error;

  @override
  PostgrestTransformBuilder<PostgrestList> select([String columns = '*']) {
    return _FakePostgrestListTransformBuilder(_singleResult, _error);
  }
}

final class _QueryState {
  PostgrestList selectResult = const [];
  Map<String, dynamic>? singleResult;
  Object? error;

  String? lastColumns;
  String? lastFilterColumn;
  Object? lastFilterValue;
  Map<String, dynamic>? lastUpsertData;
  String? lastOnConflict;
}

final class _FakeSupabaseQueryBuilder extends Fake
    implements SupabaseQueryBuilder {
  _FakeSupabaseQueryBuilder(this._state);

  final _QueryState _state;

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    _state.lastColumns = columns;
    return _FakePostgrestFilterBuilder<PostgrestList>(
      listResult: _state.selectResult,
      singleResult: _state.singleResult,
      error: _state.error,
      onFilter: (col, val) {
        _state.lastFilterColumn = col;
        _state.lastFilterValue = val;
      },
    );
  }

  @override
  PostgrestFilterBuilder<dynamic> upsert(
    Object values, {
    String? onConflict,
    bool ignoreDuplicates = false,
    bool defaultToNull = true,
  }) {
    _state.lastUpsertData = values as Map<String, dynamic>;
    _state.lastOnConflict = onConflict;
    return _FakeUpsertFilterBuilder(_state.singleResult, _state.error);
  }

  @override
  PostgrestFilterBuilder<dynamic> delete() {
    return _FakePostgrestFilterBuilder<dynamic>(
      listResult: null,
      error: _state.error,
      onFilter: (col, val) {
        _state.lastFilterColumn = col;
        _state.lastFilterValue = val;
      },
    );
  }
}

final class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient(this._queryBuilder);

  final _FakeSupabaseQueryBuilder _queryBuilder;
  String? lastTable;

  @override
  SupabaseQueryBuilder from(String table) {
    lastTable = table;
    return _queryBuilder;
  }
}

void main() {
  late _QueryState queryBuilder;
  late _FakeSupabaseClient client;
  late SupabasePostgrestAdapter adapter;

  setUp(() {
    queryBuilder = _QueryState();
    client = _FakeSupabaseClient(_FakeSupabaseQueryBuilder(queryBuilder));
    adapter = SupabasePostgrestAdapter(client);
  });

  group('fetchAll', () {
    test('retorna Success com lista de registros', () async {
      queryBuilder.selectResult = [
        {'id': '1', 'name': 'A'},
      ];

      final result = await adapter.fetchAll(table: 'items', columns: 'id,name');

      expect(client.lastTable, 'items');
      expect(queryBuilder.lastColumns, 'id,name');
      expect(
        result,
        isA<k.Success<List<Map<String, dynamic>>, k.IFailure>>().having(
          (r) => r.value,
          'value',
          [
            {'id': '1', 'name': 'A'},
          ],
        ),
      );
    });

    test('retorna Failure(e.message) em PostgrestException', () async {
      queryBuilder.error = const PostgrestException(
        message: 'permission denied',
      );

      final result = await adapter.fetchAll(table: 'items');

      expect(
        result,
        isA<k.Failure<List<Map<String, dynamic>>, k.IFailure>>().having(
          (r) => r.value.message,
          'message',
          contains('permission denied'),
        ),
      );
    });

    test('retorna Failure em exceção genérica', () async {
      queryBuilder.error = StateError('socket closed');

      final result = await adapter.fetchAll(table: 'items');

      expect(result, isA<k.Failure<List<Map<String, dynamic>>, k.IFailure>>());
      expect(
        (result as k.Failure<List<Map<String, dynamic>>, k.IFailure>)
            .value
            .message,
        contains('socket closed'),
      );
    });
  });

  group('fetchById', () {
    test('retorna Success(row) quando registro existe', () async {
      queryBuilder.singleResult = {'id': '1', 'name': 'A'};

      final result = await adapter.fetchById(table: 'items', id: '1');

      expect(queryBuilder.lastFilterColumn, 'id');
      expect(queryBuilder.lastFilterValue, '1');
      expect(
        result,
        isA<k.Success<Map<String, dynamic>?, k.IFailure>>().having(
          (r) => r.value,
          'value',
          {'id': '1', 'name': 'A'},
        ),
      );
    });

    test('retorna Success(null) quando registro não existe', () async {
      queryBuilder.singleResult = null;

      final result = await adapter.fetchById(table: 'items', id: 'missing');

      expect(
        result,
        isA<k.Success<Map<String, dynamic>?, k.IFailure>>().having(
          (r) => r.value,
          'value',
          isNull,
        ),
      );
    });

    test('retorna Failure(e.message) em PostgrestException', () async {
      queryBuilder.error = const PostgrestException(message: 'invalid uuid');

      final result = await adapter.fetchById(table: 'items', id: 'bad');

      expect(
        result,
        isA<k.Failure<Map<String, dynamic>?, k.IFailure>>().having(
          (r) => r.value.message,
          'message',
          contains('invalid uuid'),
        ),
      );
    });

    test('retorna Failure em exceção genérica', () async {
      queryBuilder.error = Exception('timeout');

      final result = await adapter.fetchById(table: 'items', id: '1');

      expect(result, isA<k.Failure<Map<String, dynamic>?, k.IFailure>>());
    });
  });

  group('upsert', () {
    test('retorna Success(row) quando upsert sucede', () async {
      queryBuilder.singleResult = {'id': '1', 'name': 'Updated'};

      final result = await adapter.upsert(
        table: 'items',
        data: {'id': '1', 'name': 'Updated'},
        onConflict: 'id',
      );

      expect(queryBuilder.lastUpsertData, {'id': '1', 'name': 'Updated'});
      expect(queryBuilder.lastOnConflict, 'id');
      expect(
        result,
        isA<k.Success<Map<String, dynamic>, k.IFailure>>().having(
          (r) => r.value,
          'value',
          {'id': '1', 'name': 'Updated'},
        ),
      );
    });

    test('retorna Failure(e.message) em PostgrestException', () async {
      queryBuilder.error = const PostgrestException(
        message: 'unique violation',
      );

      final result = await adapter.upsert(table: 'items', data: {'id': '1'});

      expect(
        result,
        isA<k.Failure<Map<String, dynamic>, k.IFailure>>().having(
          (r) => r.value.message,
          'message',
          contains('unique violation'),
        ),
      );
    });

    test('retorna Failure em exceção genérica', () async {
      queryBuilder.error = StateError('offline');

      final result = await adapter.upsert(table: 'items', data: {'id': '1'});

      expect(result, isA<k.Failure<Map<String, dynamic>, k.IFailure>>());
    });
  });

  group('deleteById', () {
    test('retorna Success(null) quando delete sucede', () async {
      final result = await adapter.deleteById(table: 'items', id: '1');

      expect(queryBuilder.lastFilterColumn, 'id');
      expect(queryBuilder.lastFilterValue, '1');
      expect(result, isA<k.Success<void, k.IFailure>>());
    });

    test('retorna Failure(e.message) em PostgrestException', () async {
      queryBuilder.error = const PostgrestException(message: 'fk violation');

      final result = await adapter.deleteById(table: 'items', id: '1');

      expect(
        result,
        isA<k.Failure<void, k.IFailure>>().having(
          (r) => r.value.message,
          'message',
          contains('fk violation'),
        ),
      );
    });

    test('retorna Failure em exceção genérica', () async {
      queryBuilder.error = Exception('network error');

      final result = await adapter.deleteById(table: 'items', id: '1');

      expect(result, isA<k.Failure<void, k.IFailure>>());
    });
  });

  group('fetchUpdatedSince', () {
    test('retorna Success com registros filtrados por updated_at', () async {
      final since = DateTime.utc(2026, 1, 1, 12, 0);
      queryBuilder.selectResult = [
        {'id': '2', 'updated_at': '2026-01-01T12:05:00.000Z'},
      ];

      final result = await adapter.fetchUpdatedSince(
        table: 'items',
        since: since,
      );

      expect(queryBuilder.lastFilterColumn, 'updated_at');
      expect(queryBuilder.lastFilterValue, '2026-01-01T12:00:00.000Z');
      expect(
        result,
        isA<k.Success<List<Map<String, dynamic>>, k.IFailure>>().having(
          (r) => r.value.length,
          'length',
          1,
        ),
      );
    });

    test('retorna Failure(e.message) em PostgrestException', () async {
      queryBuilder.error = const PostgrestException(message: 'column missing');

      final result = await adapter.fetchUpdatedSince(
        table: 'items',
        since: DateTime.utc(2026, 1, 1),
      );

      expect(
        result,
        isA<k.Failure<List<Map<String, dynamic>>, k.IFailure>>().having(
          (r) => r.value.message,
          'message',
          contains('column missing'),
        ),
      );
    });

    test('retorna Failure em exceção genérica', () async {
      queryBuilder.error = StateError('unexpected');

      final result = await adapter.fetchUpdatedSince(
        table: 'items',
        since: DateTime.utc(2026, 1, 1),
      );

      expect(result, isA<k.Failure<List<Map<String, dynamic>>, k.IFailure>>());
    });
  });
}
