import 'package:kortex_core/kortex_core.dart' as k;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_failure_mapper.dart';

/// Raw PostgREST access. Every path returns semantic [k.IFailure]s (see
/// [SupabaseFailureMapper]); prefer the CRUD data-source ports for new code.
@Deprecated('Use ISupabaseCrudDataSource / ICrudDataSource instead.')
final class SupabasePostgrestAdapter {
  const SupabasePostgrestAdapter(this._client);

  static const int defaultPageSize = 1000;

  final SupabaseClient _client;

  Future<k.IResult<T, k.IFailure>> _guard<T>(
    String table,
    Future<T> Function() action,
  ) {
    final scope = 'Supabase [$table]';
    return k.ResultGuard.run(
      action,
      mappers: [
        (error, stackTrace) =>
            SupabaseFailureMapper.map(error, stackTrace, context: scope),
      ],
      context: scope,
    );
  }

  Future<k.IResult<List<Map<String, dynamic>>, k.IFailure>> fetchAll({
    required String table,
    String columns = '*',
  }) => _guard(table, () => _client.from(table).select(columns));

  Future<k.IResult<Map<String, dynamic>?, k.IFailure>> fetchById({
    required String table,
    required String id,
    String idColumn = 'id',
    String columns = '*',
  }) => _guard(
    table,
    () => _client.from(table).select(columns).eq(idColumn, id).maybeSingle(),
  );

  Future<k.IResult<Map<String, dynamic>, k.IFailure>> upsert({
    required String table,
    required Map<String, dynamic> data,
    String? onConflict,
  }) => _guard(
    table,
    () => _client
        .from(table)
        .upsert(data, onConflict: onConflict)
        .select()
        .single(),
  );

  Future<k.IResult<void, k.IFailure>> deleteById({
    required String table,
    required String id,
    String idColumn = 'id',
  }) => _guard(table, () async {
    await _client.from(table).delete().eq(idColumn, id);
  });

  /// Fetches every changed row in deterministic `(updatedAt, id)` order.
  ///
  /// [idColumn] must be a unique, non-null text/UUID primary key. Both it and
  /// [updatedAtColumn] must be present in [columns] when used by incremental
  /// synchronization.
  Future<k.IResult<List<Map<String, dynamic>>, k.IFailure>> fetchUpdatedSince({
    required String table,
    required DateTime since,
    String updatedAtColumn = 'updated_at',
    String idColumn = 'id',
    String columns = '*',
    int pageSize = defaultPageSize,
  }) async {
    final rows = <Map<String, dynamic>>[];
    final result = await fetchUpdatedSincePages(
      table: table,
      since: since,
      updatedAtColumn: updatedAtColumn,
      idColumn: idColumn,
      columns: columns,
      pageSize: pageSize,
      onPage: (page) async => rows.addAll(page),
    );
    return switch (result) {
      k.Failure(value: final failure) => k.Failure(failure),
      k.Success() => k.Success(rows),
    };
  }

  /// Fetches all pages, invoking [onPage] once for each non-empty page.
  ///
  /// Uses keyset pagination by `(updatedAtColumn, idColumn)` to avoid offset
  /// drift when rows are mutated/deleted between pages. The first page is
  /// bounded by [since] (`>=`); subsequent pages use a keyset predicate after
  /// the last row returned. An empty page ends the pull. An exception thrown by
  /// [onPage] is returned as a failure, never rethrown.
  Future<k.IResult<int, k.IFailure>> fetchUpdatedSincePages({
    required String table,
    required DateTime since,
    required Future<void> Function(List<Map<String, dynamic>> rows) onPage,
    String updatedAtColumn = 'updated_at',
    String idColumn = 'id',
    String columns = '*',
    int pageSize = defaultPageSize,
  }) async {
    if (pageSize <= 0) {
      return const k.Failure(
        k.ValidationFailure('pageSize must be greater than zero'),
      );
    }

    return _guard(table, () async {
      var fetchedCount = 0;
      String? lastUpdatedAt;
      String? lastId;
      final sinceIso = since.toUtc().toIso8601String();
      while (true) {
        var query = _client
            .from(table)
            .select(columns)
            .gte(updatedAtColumn, sinceIso);
        final cursorTs = lastUpdatedAt;
        final cursorId = lastId;
        if (cursorTs != null && cursorId != null) {
          final escapedId = cursorId.replaceAll('"', r'\"');
          query = query.or(
            '$updatedAtColumn.gt.$cursorTs,'
            'and($updatedAtColumn.eq.$cursorTs,$idColumn.gt."$escapedId")',
          );
        }
        final rows = await query
            .order(updatedAtColumn, ascending: true)
            .order(idColumn, ascending: true)
            .limit(pageSize);
        if (rows.isEmpty) return fetchedCount;

        await onPage(rows);
        fetchedCount += rows.length;
        final lastRow = rows.last;
        final rawUpdatedAt = lastRow[updatedAtColumn];
        final rawId = lastRow[idColumn];
        if (rawId == null) {
          throw const FormatException('Sync rows require a valid id value');
        }
        lastUpdatedAt = switch (rawUpdatedAt) {
          DateTime value => value.toUtc().toIso8601String(),
          String value => DateTime.parse(value).toUtc().toIso8601String(),
          _ => throw FormatException(
            'Sync rows require a valid $updatedAtColumn value',
          ),
        };
        lastId = rawId.toString();
      }
    });
  }
}
