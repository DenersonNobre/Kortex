import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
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
        Success,
        UnexpectedFailure,
        ValidationFailure;

import 'firestore_adapter.dart';

abstract class IFirestoreDataSource extends IDataSource {
  IFirestoreDataSource(this.firestore, {required super.resource});

  final FirestoreAdapter firestore;

  Future<IResult<T, IFailure>> guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on IFailure catch (failure) {
      return Failure(failure);
    } on FirebaseException catch (error) {
      return Failure(
        InfrastructureFailure(
          'Firestore [$resource]: ${error.message ?? error.code}',
          error,
        ),
      );
    } catch (error, stackTrace) {
      return Failure(
        UnexpectedFailure(
          error: error,
          stackTrace: stackTrace,
          message: 'Firestore [$resource]: $error',
        ),
      );
    }
  }

  IFailure adapterFailure(String value) =>
      InfrastructureFailure('Firestore [$resource]: $value', value);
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
    final id = map['id']?.toString();
    if (id == null || id.isEmpty) {
      return Future.value(
        const Failure(
          ValidationFailure('Field "id" is required for Firestore create.'),
        ),
      );
    }
    return guard(() async {
      final result = await firestore.upsert(
        collection: resource,
        id: id,
        data: map,
        merge: false,
      );
      return switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw adapterFailure(value),
      };
    });
  }
}

mixin FirestoreReadAllResource on IFirestoreDataSource
    implements IReadAllDataSource {
  @override
  Future<IResult<List<Map<String, dynamic>>, IFailure>> readAll(Query? query) {
    final paginate = query?.paginate;
    final skip = ((paginate?.skip ?? 0) < 0) ? 0 : (paginate?.skip ?? 0);
    final take = paginate?.take;
    if (take != null && take == 0) {
      return Future.value(const Success(<Map<String, dynamic>>[]));
    }
    final effectiveTake = (take != null && take > 0) ? take : null;
    final limit = effectiveTake != null ? skip + effectiveTake : null;

    return guard(() async {
      final result = await firestore.fetchAll(
        collection: resource,
        where: query?.filter?.fields,
        limit: limit,
      );
      var rows = switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw adapterFailure(value),
      };

      // Defensive in-memory filter for correctness even if a backend ignores it.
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

      if (skip > 0) {
        rows = rows.skip(skip).toList(growable: false);
      }
      if (effectiveTake != null) {
        rows = rows.take(effectiveTake).toList(growable: false);
      }

      return rows;
    });
  }
}

mixin FirestoreReadByIdResource on IFirestoreDataSource
    implements IReadByIdDataSource {
  @override
  Future<IResult<Map<String, dynamic>?, IFailure>> readById(KeyValue keyValue) {
    final id = keyValue.value.toString();
    if (id.isEmpty) {
      return Future.value(
        const Failure(
          ValidationFailure('Field "id" is required for Firestore readById.'),
        ),
      );
    }
    return guard(() async {
      final result = await firestore.fetchById(collection: resource, id: id);
      return switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw adapterFailure(value),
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
    final id = keyValue.value.toString();
    if (id.isEmpty) {
      return Future.value(
        const Failure(
          ValidationFailure('Field "id" is required for Firestore update.'),
        ),
      );
    }
    return guard(() async {
      final result = await firestore.upsert(
        collection: resource,
        id: id,
        data: map,
        merge: true,
      );
      return switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw adapterFailure(value),
      };
    });
  }
}

mixin FirestoreDeleteResource on IFirestoreDataSource
    implements IDeleteDataSource {
  @override
  Future<IResult<Object?, IFailure>> delete(KeyValue keyValue) {
    final id = keyValue.value.toString();
    if (id.isEmpty) {
      return Future.value(
        const Failure(
          ValidationFailure('Field "id" is required for Firestore delete.'),
        ),
      );
    }
    return guard(() async {
      final result = await firestore.deleteById(collection: resource, id: id);
      return switch (result) {
        Success() => true,
        Failure(:final value) => throw adapterFailure(value),
      };
    });
  }
}
