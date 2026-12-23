import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart' as k;
import 'package:kortex_supabase/kortex_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class _FakeRequest {
  String? since;
  String? orFilter;
  final List<String> orderColumns = <String>[];
  int? rangeStart;
  int? rangeEnd;
  int? limit;
}

final class _FakePostgrestServer {
  _FakePostgrestServer({
    required List<Map<String, dynamic>> rows,
    this.maxRows = 2,
  }) : rows = List<Map<String, dynamic>>.of(rows);

  final List<Map<String, dynamic>> rows;
  final int maxRows;
  final List<_FakeRequest> requests = <_FakeRequest>[];

  ({String updatedAt, String id})? _parseKeyset(String? filter) {
    if (filter == null) return null;
    final match = RegExp(
      r'''^(.+)\.gt\.(.+),and\((.+)\.eq\.(.+),(.+)\.gt\."?(.+?)"?\)$''',
    ).firstMatch(filter);
    if (match == null) return null;
    return (updatedAt: match.group(4)!, id: match.group(6)!);
  }

  int _compare(String updatedAtA, String idA, String updatedAtB, String idB) {
    final ts = DateTime.parse(updatedAtA).compareTo(DateTime.parse(updatedAtB));
    if (ts != 0) return ts;
    return idA.compareTo(idB);
  }

  PostgrestList respond(_FakeRequest request) {
    var selected = rows.where((row) {
      final since = request.since;
      if (since == null) return true;
      final updatedAt = DateTime.parse(row['updated_at'] as String);
      return !updatedAt.isBefore(DateTime.parse(since));
    }).toList();

    final keyset = _parseKeyset(request.orFilter);
    if (keyset != null) {
      selected = selected.where((row) {
        final updatedAt = row['updated_at'] as String;
        final id = row['id'].toString();
        return _compare(updatedAt, id, keyset.updatedAt, keyset.id) > 0;
      }).toList();
    }

    if (request.orderColumns.isNotEmpty) {
      selected.sort((left, right) {
        for (final column in request.orderColumns) {
          final comparison = column == 'updated_at'
              ? DateTime.parse(left[column] as String)
                  .compareTo(DateTime.parse(right[column] as String))
              : left[column].toString().compareTo(right[column].toString());
          if (comparison != 0) return comparison;
        }
        return 0;
      });
    }

    final limit = request.limit ?? ((request.rangeEnd != null && request.rangeStart != null)
        ? (request.rangeEnd! - request.rangeStart! + 1)
        : maxRows);
    final effectiveLimit = math.min(limit, maxRows);

    final start = request.rangeStart;
    if (start != null && request.orFilter == null) {
      if (start >= selected.length) return <Map<String, dynamic>>[];
      final end = math.min(start + effectiveLimit, selected.length);
      selected = selected.sublist(start, end);
    } else {
      selected = selected.take(effectiveLimit).toList(growable: false);
    }

    return selected.take(effectiveLimit).toList(growable: false);
  }
}

final class _FakePostgrestTransformBuilder extends Fake
    implements PostgrestTransformBuilder<PostgrestList> {
  _FakePostgrestTransformBuilder(this._server, this._request);

  final _FakePostgrestServer _server;
  final _FakeRequest _request;

  @override
  PostgrestTransformBuilder<PostgrestList> order(
    String column, {
    bool ascending = true,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    _request.orderColumns.add(column);
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> limit(
    int count, {
    String? referencedTable,
  }) {
    _request.limit = count;
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> range(
    int from,
    int to, {
    String? referencedTable,
  }) {
    _request.rangeStart = from;
    _request.rangeEnd = to;
    return this;
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) {
    return Future<PostgrestList>.sync(() => _server.respond(_request))
        .then(onValue, onError: onError);
  }
}

final class _FakePostgrestFilterBuilder extends Fake
    implements PostgrestFilterBuilder<PostgrestList> {
  _FakePostgrestFilterBuilder(this._server, this._request);

  final _FakePostgrestServer _server;
  final _FakeRequest _request;

  @override
  PostgrestFilterBuilder<PostgrestList> gte(String column, Object value) {
    _request.since = value.toString();
    return this;
  }

  @override
  PostgrestFilterBuilder<PostgrestList> or(
    String filters, {
    String? referencedTable,
  }) {
    _request.orFilter = filters;
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> order(
    String column, {
    bool ascending = true,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    _request.orderColumns.add(column);
    return _FakePostgrestTransformBuilder(_server, _request);
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) {
    return Future<PostgrestList>.sync(() => _server.respond(_request))
        .then(onValue, onError: onError);
  }
}

final class _FakeSupabaseQueryBuilder extends Fake
    implements SupabaseQueryBuilder {
  _FakeSupabaseQueryBuilder(this._server);

  final _FakePostgrestServer _server;

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    final request = _FakeRequest();
    _server.requests.add(request);
    return _FakePostgrestFilterBuilder(_server, request);
  }
}

final class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient(this._server);

  final _FakePostgrestServer _server;

  @override
  SupabaseQueryBuilder from(String table) {
    return _FakeSupabaseQueryBuilder(_server);
  }
}

Map<String, dynamic> _row(String id, String updatedAt) {
  return <String, dynamic>{'id': id, 'updated_at': updatedAt};
}

SupabaseIncrementalSync _sync(
  _FakePostgrestServer server,
  ISupabaseSyncCursorStore store,
) {
  return SupabaseIncrementalSync(
    SupabasePostgrestAdapter(_FakeSupabaseClient(server)),
    store,
  );
}

void main() {
  group('Supabase incremental pull integrity', () {
    test('adapter reads every range with deterministic ordering', () async {
      // The server caps every response at 2 rows while the adapter asks for
      // 1000-row pages, so each keyset page starts after the last row that
      // was actually returned instead of advancing by a fixed offset.
      final server = _FakePostgrestServer(
        rows: [
          _row('3', '2026-01-01T03:00:00.000Z'),
          _row('1', '2026-01-01T01:00:00.000Z'),
          _row('5', '2026-01-01T05:00:00.000Z'),
          _row('2', '2026-01-01T02:00:00.000Z'),
          _row('4', '2026-01-01T04:00:00.000Z'),
        ],
        maxRows: 2,
      );
      final adapter = SupabasePostgrestAdapter(_FakeSupabaseClient(server));

      final result = await adapter.fetchUpdatedSince(
        table: 'tasks',
        since: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );

      expect(result, isA<k.Success<List<Map<String, dynamic>>, k.IFailure>>());
      final rows =
          (result as k.Success<List<Map<String, dynamic>>, k.IFailure>).value;
      expect(rows.map((row) => row['id']), ['1', '2', '3', '4', '5']);
      // 2 + 2 + 1 rows, then the empty page that ends the pull.
      expect(server.requests, hasLength(4));
      for (final request in server.requests) {
        expect(request.orderColumns, ['updated_at', 'id']);
        expect(request.limit, SupabasePostgrestAdapter.defaultPageSize);
      }
      // First page has no keyset cursor; subsequent pages do.
      expect(server.requests.first.orFilter, isNull);
      expect(server.requests[1].orFilter, isNotNull);
      expect(server.requests[2].orFilter, isNotNull);
      expect(server.requests[3].orFilter, isNotNull);
    });

    test('pull applies all rows from every page', () async {
      final server = _FakePostgrestServer(
        rows: [
          _row('3', '2026-01-01T03:00:00.000Z'),
          _row('1', '2026-01-01T01:00:00.000Z'),
          _row('5', '2026-01-01T05:00:00.000Z'),
          _row('2', '2026-01-01T02:00:00.000Z'),
          _row('4', '2026-01-01T04:00:00.000Z'),
        ],
      );
      final store = InMemorySupabaseSyncCursorStore();
      final delivered = <String>[];

      final result = await _sync(server, store).pull(
        table: 'tasks',
        onRows: (rows) async =>
            delivered.addAll(rows.map((row) => row['id'] as String)),
      );

      expect(result, isA<k.Success<SupabaseSyncReport, k.IFailure>>());
      expect(delivered, ['1', '2', '3', '4', '5']);
      expect(await store.readCursor('tasks'), DateTime.utc(2026, 1, 1, 5));
    });

    test('equal timestamps retain every id and later tied rows', () async {
      const timestamp = '2026-01-01T01:00:00.000Z';
      final server = _FakePostgrestServer(
        rows: [
          _row('b', timestamp),
          _row('a', timestamp),
          _row('c', timestamp),
        ],
      );
      final store = InMemorySupabaseSyncCursorStore();
      final sync = _sync(server, store);
      final delivered = <String>[];

      Future<void> pull() async {
        final result = await sync.pull(
          table: 'tasks',
          onRows: (rows) async =>
              delivered.addAll(rows.map((row) => row['id'] as String)),
        );
        expect(result, isA<k.Success<SupabaseSyncReport, k.IFailure>>());
      }

      await pull();
      expect(delivered, ['a', 'b', 'c']);

      server.rows.add(_row('d', timestamp));
      await pull();
      expect(delivered, ['a', 'b', 'c', 'd']);
      expect(await store.readCursor('tasks'), DateTime.parse(timestamp));
    });

    test('a failed middle batch preserves the previous cursor', () async {
      final previousCursor = DateTime.utc(2025, 12, 31);
      final store = InMemorySupabaseSyncCursorStore();
      await store.saveCursor('tasks', previousCursor);
      final server = _FakePostgrestServer(
        rows: [
          _row('1', '2026-01-01T01:00:00.000Z'),
          _row('2', '2026-01-01T02:00:00.000Z'),
          _row('3', '2026-01-01T03:00:00.000Z'),
          _row('4', '2026-01-01T04:00:00.000Z'),
          _row('5', '2026-01-01T05:00:00.000Z'),
        ],
      );
      final delivered = <String>[];

      final result = await _sync(server, store).pull(
        table: 'tasks',
        onRows: (rows) async {
          if (rows.any((row) => row['id'] == '3')) {
            throw StateError('batch failed');
          }
          delivered.addAll(rows.map((row) => row['id'] as String));
        },
      );

      expect(result, isA<k.Failure<SupabaseSyncReport, k.IFailure>>());
      expect(
        (result as k.Failure<SupabaseSyncReport, k.IFailure>).value.message,
        contains('batch failed'),
      );
      expect(delivered, ['1', '2']);
      expect(await store.readCursor('tasks'), previousCursor);
    });

    test('repeating a completed pull does not reapply rows', () async {
      final server = _FakePostgrestServer(
        rows: [
          _row('1', '2026-01-01T01:00:00.000Z'),
          _row('2', '2026-01-01T02:00:00.000Z'),
          _row('3', '2026-01-01T02:00:00.000Z'),
        ],
      );
      final store = InMemorySupabaseSyncCursorStore();
      final sync = _sync(server, store);
      final delivered = <String>[];

      Future<SupabaseSyncReport> pull() async {
        final result = await sync.pull(
          table: 'tasks',
          onRows: (rows) async =>
              delivered.addAll(rows.map((row) => row['id'] as String)),
        );
        expect(result, isA<k.Success<SupabaseSyncReport, k.IFailure>>());
        return (result as k.Success<SupabaseSyncReport, k.IFailure>).value;
      }

      await pull();
      final secondReport = await pull();

      expect(delivered, ['1', '2', '3']);
      expect(secondReport.pulledCount, 0);
      expect(secondReport.newCursor, DateTime.utc(2026, 1, 1, 2));
    });

    test(
      'keyset pagination keeps rows when a row is deleted between pages (offset drift)',
      () async {
        const t1 = '2026-01-01T01:00:00.000Z';
        const t2 = '2026-01-01T02:00:00.000Z';
        const t3 = '2026-01-01T03:00:00.000Z';
        final server = _FakePostgrestServer(
          rows: [
            _row('a', t1),
            _row('b', t1), // tie on updated_at
            _row('c', t2),
            _row('d', t2), // tie on updated_at
            _row('e', t3),
          ],
          maxRows: 2,
        );
        final store = InMemorySupabaseSyncCursorStore();
        final sync = _sync(server, store);
        final delivered = <String>[];

        final result = await sync.pull(
          table: 'tasks',
          onRows: (rows) async {
            delivered.addAll(rows.map((row) => row['id'] as String));
            // Simulate deletion between pages: remove 'a' after first page.
            if (rows.any((row) => row['id'] == 'a')) {
              server.rows.removeWhere((row) => row['id'] == 'a');
            }
          },
        );

        expect(result, isA<k.Success<SupabaseSyncReport, k.IFailure>>());
        expect(delivered, ['a', 'b', 'c', 'd', 'e']);
        expect(await store.readCursor('tasks'), DateTime.parse(t3));
      },
    );
  });
}
