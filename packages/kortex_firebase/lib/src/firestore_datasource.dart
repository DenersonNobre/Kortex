import 'package:kortex_core/core/core.dart'
    show
        Failure,
        ICreateDataSource,
        ICrudDataSource,
        IDataSource,
        IDeleteDataSource,
        IFailure,
        IReadAllDataSource,
        IReadByIdDataSource,
        IResult,
        IUpdateDataSource,
        InfrastructureFailure,
        KeyValue,
        Query,
        Success;

import 'firestore_adapter.dart';

abstract class IFirestoreDataSource extends IDataSource {
  IFirestoreDataSource(this.firestore, {required super.resource});

  final FirestoreAdapter firestore;

  Future<IResult<T, IFailure>> guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (error) {
      return Failure(InfrastructureFailure('Firestore [$resource]: $error'));
    }
  }
}

abstract class IFirestoreCrudDataSource extends IFirestoreDataSource
    with
        FirestoreCreateResource,
        FirestoreReadAllResource,
        FirestoreReadByIdResource,
        FirestoreUpdateResource,
        FirestoreDeleteResource
    implements ICrudDataSource {
  IFirestoreCrudDataSource(super.firestore, {required super.resource});
}

mixin FirestoreCreateResource on IFirestoreDataSource
    implements ICreateDataSource {
  @override
  Future<IResult<Object?, IFailure>> create(Map<String, dynamic> map) {
    return guard(() async {
      final id = map['id']?.toString();
      if (id == null || id.isEmpty) {
        throw ArgumentError('Field "id" is required for Firestore create.');
      }
      final result = await firestore.upsert(
        collection: resource,
        id: id,
        data: map,
        merge: false,
      );
      return switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw Exception(value),
      };
    });
  }
}

mixin FirestoreReadAllResource on IFirestoreDataSource
    implements IReadAllDataSource {
  @override
  Future<IResult<List<Map<String, dynamic>>, IFailure>> readAll(Query? query) {
    return guard(() async {
      final result = await firestore.fetchAll(collection: resource);
      var rows = switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw Exception(value),
      };

      final fields = query?.filter?.fields;
      if (fields != null && fields.isNotEmpty) {
        rows = rows
            .where(
              (row) => fields.entries.every(
                (entry) => row[entry.key] == entry.value,
              ),
            )
            .toList(growable: false);
      }

      final paginate = query?.paginate;
      if (paginate != null) {
        final skip = paginate.skip;
        if (skip != null && skip > 0) {
          rows = rows.skip(skip).toList(growable: false);
        }
        final take = paginate.take;
        if (take != null && take >= 0) {
          rows = rows.take(take).toList(growable: false);
        }
      }

      return rows;
    });
  }
}

mixin FirestoreReadByIdResource on IFirestoreDataSource
    implements IReadByIdDataSource {
  @override
  Future<IResult<Map<String, dynamic>?, IFailure>> readById(KeyValue keyValue) {
    return guard(() async {
      final result = await firestore.fetchById(
        collection: resource,
        id: keyValue.value.toString(),
      );
      return switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw Exception(value),
      };
    });
  }
}

mixin FirestoreUpdateResource on IFirestoreDataSource
    implements IUpdateDataSource {
  @override
  Future<IResult<Object?, IFailure>> update(
    KeyValue keyValue,
    Map<String, dynamic> map,
  ) {
    return guard(() async {
      final result = await firestore.upsert(
        collection: resource,
        id: keyValue.value.toString(),
        data: map,
        merge: true,
      );
      return switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw Exception(value),
      };
    });
  }
}

mixin FirestoreDeleteResource on IFirestoreDataSource
    implements IDeleteDataSource {
  @override
  Future<IResult<Object?, IFailure>> delete(KeyValue keyValue) {
    return guard(() async {
      final result = await firestore.deleteById(
        collection: resource,
        id: keyValue.value.toString(),
      );
      return switch (result) {
        Success() => true,
        Failure(:final value) => throw Exception(value),
      };
    });
  }
}
