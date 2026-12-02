import 'package:kortex_core/kortex_core.dart' as k;
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabasePostgrestAdapter {
  const SupabasePostgrestAdapter(this._client);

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

  Future<k.IResult<List<Map<String, dynamic>>, String>> fetchUpdatedSince({
    required String table,
    required DateTime since,
    String updatedAtColumn = 'updated_at',
    String columns = '*',
  }) async {
    try {
      final rows = await _client
          .from(table)
          .select(columns)
          .gte(updatedAtColumn, since.toUtc().toIso8601String());
      return k.Success(rows);
    } on PostgrestException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }
}
