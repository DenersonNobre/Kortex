import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart' as k;
import 'package:kortex_supabase/kortex_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class _FakeTransformBuilder<T> extends Fake
    implements PostgrestTransformBuilder<T> {
  _FakeTransformBuilder(this._result, [this._error]);

  final T _result;
  final Object? _error;

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    return _FakeTransformBuilder<PostgrestMap>(
      (_result is List && (_result as List).isNotEmpty)
          ? (_result as List).first as PostgrestMap
          : (_result is PostgrestMap ? _result as PostgrestMap : const {}),
      _error,
    );
  }

  @override
  PostgrestTransformBuilder<PostgrestMap?> maybeSingle() {
    return _FakeTransformBuilder<PostgrestMap?>(
      _result is PostgrestMap? ? _result as PostgrestMap? : null,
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

final class _FakeFilterBuilder<T> extends Fake
    implements PostgrestFilterBuilder<T> {
  _FakeFilterBuilder(this._result, {this.error, this.onEq, this.onRange});

  final T _result;
  final Object? error;
  final void Function(String column, Object value)? onEq;
  final void Function(int from, int to)? onRange;

  @override
  PostgrestFilterBuilder<T> eq(String column, Object value) {
    onEq?.call(column, value);
    return this;
  }

  @override
  PostgrestTransformBuilder<T> range(
    int from,
    int to, {
    String? referencedTable,
  }) {
    onRange?.call(from, to);
    return _FakeTransformBuilder<T>(_result, error);
  }

  @override
  PostgrestTransformBuilder<PostgrestList> select([String columns = '*']) {
    final list = switch (_result) {
      PostgrestList l => l,
      PostgrestMap m => [m],
      _ => const <PostgrestMap>[],
    };
    return _FakeTransformBuilder<PostgrestList>(list, error);
  }

  @override
  PostgrestTransformBuilder<PostgrestMap?> maybeSingle() {
    return _FakeTransformBuilder<PostgrestMap?>(
      _result is PostgrestMap? ? _result as PostgrestMap? : null,
      error,
    );
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) {
    if (error != null) {
      return Future<T>.error(error!).then(onValue, onError: onError);
    }
    return Future<T>.value(_result).then(onValue, onError: onError);
  }
}

final class _FakeQueryBuilder extends Fake implements SupabaseQueryBuilder {
  _FakeQueryBuilder({
    this.rows = const [],
    this.singleRow,
    this.error,
    this.onEq,
    this.onRange,
  });

  final List<Map<String, dynamic>> rows;
  final Map<String, dynamic>? singleRow;
  final Object? error;
  final void Function(String column, Object value)? onEq;
  final void Function(int from, int to)? onRange;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) {
    return _FakeFilterBuilder<List<Map<String, dynamic>>>(
      rows,
      error: error,
      onEq: onEq,
      onRange: onRange,
    );
  }

  @override
  PostgrestFilterBuilder<dynamic> insert(
    Object values, {
    bool defaultToNull = true,
  }) {
    return _FakeFilterBuilder<dynamic>(
      singleRow ?? values,
      error: error,
      onEq: onEq,
      onRange: onRange,
    );
  }

  @override
  PostgrestFilterBuilder<dynamic> update(
    Map<dynamic, dynamic> values, {
    bool defaultToNull = true,
  }) {
    return _FakeFilterBuilder<dynamic>(
      rows,
      error: error,
      onEq: onEq,
      onRange: onRange,
    );
  }

  @override
  PostgrestFilterBuilder<dynamic> delete() {
    return _FakeFilterBuilder<dynamic>(
      rows,
      error: error,
      onEq: onEq,
      onRange: onRange,
    );
  }
}

final class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient(this._builder);

  final _FakeQueryBuilder _builder;

  @override
  SupabaseQueryBuilder from(String table) => _builder;
}

final class _TestCrudDataSource extends ISupabaseCrudDataSource {
  _TestCrudDataSource(super.client) : super(resource: 'tasks');
}

void main() {
  group('ISupabaseCrudDataSource', () {
    test('create retorna Success com registro inserido', () async {
      final client = _FakeSupabaseClient(
        _FakeQueryBuilder(singleRow: {'id': '1', 'title': 'Task'}),
      );
      final ds = _TestCrudDataSource(client);

      final result = await ds.create({'title': 'Task'});

      expect(result, isA<k.Success<Object?, k.IFailure>>());
      expect(
        (result as k.Success<Object?, k.IFailure>).value,
        equals({'id': '1', 'title': 'Task'}),
      );
    });

    test('readAll aplica filtros e paginação quando informados', () async {
      final eqCalls = <(String, Object)>[];
      (int, int)? rangeCall;
      final client = _FakeSupabaseClient(
        _FakeQueryBuilder(
          rows: [
            {'id': '1', 'done': false},
          ],
          onEq: (c, v) => eqCalls.add((c, v)),
          onRange: (from, to) => rangeCall = (from, to),
        ),
      );
      final ds = _TestCrudDataSource(client);

      final result = await ds.readAll(
        const k.Query(
          filter: k.Filter({'done': false}),
          paginate: k.Paginate(skip: 5, take: 10),
        ),
      );

      expect(result, isA<k.Success<List<Map<String, dynamic>>, k.IFailure>>());
      expect(eqCalls, equals([('done', false)]));
      expect(rangeCall, equals((5, 14)));
    });

    test('readById retorna Success com null quando não encontrado', () async {
      final client = _FakeSupabaseClient(_FakeQueryBuilder(rows: const []));
      final ds = _TestCrudDataSource(client);

      final result = await ds.readById(const k.KeyValue(key: 'id', value: '9'));

      expect(result, isA<k.Success<Map<String, dynamic>?, k.IFailure>>());
      expect(
        (result as k.Success<Map<String, dynamic>?, k.IFailure>).value,
        isNull,
      );
    });

    test(
      'update e delete delegam com eq(key, value) e retornam Success',
      () async {
        final eqCalls = <(String, Object)>[];
        final client = _FakeSupabaseClient(
          _FakeQueryBuilder(
            rows: [
              {'id': '1', 'title': 'Updated'},
            ],
            onEq: (c, v) => eqCalls.add((c, v)),
          ),
        );
        final ds = _TestCrudDataSource(client);

        final updateResult = await ds.update(
          const k.KeyValue(key: 'id', value: '1'),
          {'title': 'Updated'},
        );
        final deleteResult = await ds.delete(
          const k.KeyValue(key: 'id', value: '1'),
        );

        expect(updateResult, isA<k.Success<Object?, k.IFailure>>());
        expect(deleteResult, isA<k.Success<Object?, k.IFailure>>());
        expect(eqCalls, equals([('id', '1'), ('id', '1')]));
      },
    );

    test('guard converte exceção em InfrastructureFailure', () async {
      final client = _FakeSupabaseClient(
        _FakeQueryBuilder(error: const PostgrestException(message: 'boom')),
      );
      final ds = _TestCrudDataSource(client);

      final result = await ds.readAll(null);

      expect(result, isA<k.Failure<List<Map<String, dynamic>>, k.IFailure>>());
      final failure =
          (result as k.Failure<List<Map<String, dynamic>>, k.IFailure>).value;
      expect(failure, isA<k.InfrastructureFailure>());
      expect(failure.message, contains('Supabase [tasks]'));
    });
  });
}
