import 'package:kortex_core/core/core.dart'
    show
        ICreateDataSource,
        ICrudDataSource,
        IDataSource,
        IDeleteDataSource,
        IFailure,
        IReadAllDataSource,
        IReadByIdDataSource,
        IResult,
        IUpdateDataSource,
        KeyValue,
        Query,
        ResultGuard;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_failure_mapper.dart';

abstract class ISupabaseDataSource extends IDataSource {
  ISupabaseDataSource(this.client, {required super.resource});

  final SupabaseClient client;

  /// Wraps a raw PostgREST call so errors flow as semantic [IFailure]s (see
  /// [SupabaseFailureMapper]) preserving cause and `StackTrace`.
  Future<IResult<T, IFailure>> guard<T>(Future<T> Function() action) {
    return ResultGuard.run(
      action,
      mappers: [
        (error, stackTrace) => SupabaseFailureMapper.map(
          error,
          stackTrace,
          context: 'Supabase [$resource]',
        ),
      ],
      context: 'Supabase [$resource]',
    );
  }
}

abstract class ISupabaseCrudDataSource extends ISupabaseDataSource
    with
        SupabaseCreateResource,
        SupabaseReadAllResource,
        SupabaseReadByIdResource,
        SupabaseUpdateResource,
        SupabaseDeleteResource
    implements ICrudDataSource {
  ISupabaseCrudDataSource(super.client, {required super.resource});
}

mixin SupabaseCreateResource on ISupabaseDataSource
    implements ICreateDataSource {
  @override
  Future<IResult<Object?, IFailure>> create(Map<String, dynamic> map) {
    return guard(() async {
      return client.from(resource).insert(map).select().single();
    });
  }
}

mixin SupabaseReadAllResource on ISupabaseDataSource
    implements IReadAllDataSource {
  @override
  Future<IResult<List<Map<String, dynamic>>, IFailure>> readAll(Query? query) {
    return guard(() async {
      var builder = client.from(resource).select();
      final fields = query?.filter?.fields;
      if (fields != null && fields.isNotEmpty) {
        for (final entry in fields.entries) {
          builder = builder.eq(entry.key, entry.value as Object);
        }
      }
      final take = query?.paginate?.take;
      final skip = query?.paginate?.skip ?? 0;
      if (take != null) {
        return await builder.range(skip, skip + take - 1);
      }
      return await builder;
    });
  }
}

mixin SupabaseReadByIdResource on ISupabaseDataSource
    implements IReadByIdDataSource {
  @override
  Future<IResult<Map<String, dynamic>?, IFailure>> readById(KeyValue keyValue) {
    return guard(() async {
      return client
          .from(resource)
          .select()
          .eq(keyValue.key, keyValue.value as Object)
          .maybeSingle();
    });
  }
}

mixin SupabaseUpdateResource on ISupabaseDataSource
    implements IUpdateDataSource {
  @override
  Future<IResult<Object?, IFailure>> update(
    KeyValue keyValue,
    Map<String, dynamic> map,
  ) {
    return guard(() async {
      return client
          .from(resource)
          .update(map)
          .eq(keyValue.key, keyValue.value as Object)
          .select();
    });
  }
}

mixin SupabaseDeleteResource on ISupabaseDataSource
    implements IDeleteDataSource {
  @override
  Future<IResult<Object?, IFailure>> delete(KeyValue keyValue) {
    return guard(() async {
      return client
          .from(resource)
          .delete()
          .eq(keyValue.key, keyValue.value as Object)
          .select();
    });
  }
}
