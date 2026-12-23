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
        KeyValue,
        Query,
        ResultGuard,
        Success,
        ValidationFailure;

import 'firebase_failure_mapper.dart';
import 'firestore_adapter.dart';

abstract class IFirestoreDataSource extends IDataSource {
  IFirestoreDataSource(this.firestore, {required super.resource});

  final FirestoreAdapter firestore;

  /// Runs [action] translating errors into semantic [IFailure]s (see
  /// [FirebaseFailureMapper]); an [IFailure] thrown inside passes through.
  Future<IResult<T, IFailure>> guard<T>(Future<T> Function() action) {
    return ResultGuard.run(
      action,
      mappers: [
        (error, stackTrace) => FirebaseFailureMapper.map(
          error,
          stackTrace,
          context: 'Firestore [$resource]',
        ),
      ],
      context: 'Firestore [$resource]',
    );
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
        Failure(:final value) => throw value,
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
    final cursor = paginate?.cursor;
    final hasCursor = switch (cursor) {
      null => false,
      String value => value.isNotEmpty,
      List<Object?>() => true,
      _ => false,
    };
    if (cursor != null && !hasCursor) {
      return Future.value(
        const Failure(
          ValidationFailure(
            'paginate.cursor must be a non-empty String or List<Object?>.',
          ),
        ),
      );
    }
    final limit = effectiveTake != null
        ? (hasCursor ? effectiveTake : skip + effectiveTake)
        : null;

    return guard(() async {
      final result = await firestore.fetchAll(
        collection: resource,
        where: query?.filter?.fields,
        startAfter: cursor,
        limit: limit,
      );
      var rows = switch (result) {
        Success(:final value) => value,
        Failure(:final value) => throw value,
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

      if (!hasCursor && skip > 0) {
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
        Failure(:final value) => throw value,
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
        Failure(:final value) => throw value,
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
        Failure(:final value) => throw value,
      };
    });
  }
}
