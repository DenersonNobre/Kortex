import 'package:kortex_core/kortex_core.dart' as k;
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabasePostgrestAdapter {
  const SupabasePostgrestAdapter(this._client);

  static const int defaultPageSize = 1000;

  final SupabaseClient _client;

  Future<k.IResult<List<Map<String, dynamic>>, String>> fetchAll({
    required String table,
    String columns = '*',
  }) async {
    try {
      final rows = await _client.from(table).select(columns);
      return k.Success(rows);
    } on PostgrestException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<Map<String, dynamic>?, String>> fetchById({
    required String table,
    required String id,
    String idColumn = 'id',
    String columns = '*',
  }) async {
    try {
      final row = await _client
          .from(table)
          .select(columns)
          .eq(idColumn, id)
          .maybeSingle();
      return k.Success(row);
    } on PostgrestException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<Map<String, dynamic>, String>> upsert({
    required String table,
    required Map<String, dynamic> data,
    String? onConflict,
  }) async {
    try {
      final row = await _client
          .from(table)
          .upsert(data, onConflict: onConflict)
          .select()
          .single();
      return k.Success(row);
    } on PostgrestException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<void, String>> deleteById({
    required String table,
    required String id,
    String idColumn = 'id',
  }) async {
    try {
      await _client.from(table).delete().eq(idColumn, id);
      return const k.Success(null);
    } on PostgrestException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  /// Fetches every changed row in deterministic `(updatedAt, id)` order.
  ///
  /// [idColumn] must be a unique, non-null text/UUID primary key. Both it and
  /// [updatedAtColumn] must be present in [columns] when used by incremental
  /// synchronization.
  Future<k.IResult<List<Map<String, dynamic>>, String>> fetchUpdatedSince({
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
  /// Ranges advance by the number of rows actually returned, so a server-side
  /// row cap smaller than [pageSize] cannot skip records. An empty page ends
  /// the pull rather than treating a short page as complete.
  Future<k.IResult<int, String>> fetchUpdatedSincePages({
    required String table,
    required DateTime since,
    required Future<void> Function(List<Map<String, dynamic>> rows) onPage,
    String updatedAtColumn = 'updated_at',
    String idColumn = 'id',
    String columns = '*',
    int pageSize = defaultPageSize,
  }) async {
    if (pageSize <= 0) {
      return const k.Failure('pageSize must be greater than zero');
    }

    var offset = 0;
    var fetchedCount = 0;
    try {
      while (true) {
        final rows = await _client
            .from(table)
            .select(columns)
            .gte(updatedAtColumn, since.toUtc().toIso8601String())
            .order(updatedAtColumn, ascending: true)
            .order(idColumn, ascending: true)
            .range(offset, offset + pageSize - 1);
        if (rows.isEmpty) return k.Success(fetchedCount);

        await onPage(rows);
        fetchedCount += rows.length;
        offset += rows.length;
      }
    } on PostgrestException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }
}
