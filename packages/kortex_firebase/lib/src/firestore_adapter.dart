import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kortex_core/kortex_core.dart' as k;

import 'firebase_failure_mapper.dart';

/// Raw Firestore access. Every path returns semantic [k.IFailure]s (see
/// [FirebaseFailureMapper]); prefer the CRUD data-source ports for new code.
@Deprecated('Use IFirestoreCrudDataSource / ICrudDataSource instead.')
final class FirestoreAdapter {
  const FirestoreAdapter(this._firestore);

  /// Map key that carries the Firestore document id in every returned row.
  static const String idField = 'id';

  final FirebaseFirestore _firestore;

  Future<k.IResult<T, k.IFailure>> _guard<T>(
    String collection,
    Future<T> Function() action,
  ) {
    final scope = 'Firestore [$collection]';
    return k.ResultGuard.run(
      action,
      mappers: [
        (error, stackTrace) =>
            FirebaseFailureMapper.map(error, stackTrace, context: scope),
      ],
      context: scope,
    );
  }

  /// Fetches the rows of [collection], letting Firestore apply [where],
  /// [startAfter] and [limit] before any document is transmitted.
  ///
  /// [where] holds `field -> value` equality filters combined with AND. A
  /// `null` value selects the documents whose field is null. A [String] value
  /// for [idField] is matched against the document id, so rows that do not
  /// store the field are found as well; every other value is sent as given and
  /// must be of a type Firestore supports.
  ///
  /// [startAfter] is an opaque cursor: a `String` is treated as a document id
  /// (`orderBy(documentId).startAfter([id])`); a `List<Object?>` is forwarded
  /// as `startAfter(values)`.
  ///
  /// [limit] caps how many documents are read. Zero returns an empty list
  /// without reading, and a negative value is rejected.
  Future<k.IResult<List<Map<String, dynamic>>, k.IFailure>> fetchAll({
    required String collection,
    Map<String, Object?>? where,
    Object? startAfter,
    int? limit,
  }) async {
    if (limit != null && limit < 0) {
      return const k.Failure(
        k.ValidationFailure('limit must be greater than or equal to zero'),
      );
    }
    if (limit == 0) {
      return k.Success(const <Map<String, dynamic>>[]);
    }
    return _guard(collection, () async {
      var query = _filtered(_firestore.collection(collection), where);
      if (startAfter is String && startAfter.isNotEmpty) {
        query = query.orderBy(FieldPath.documentId).startAfter([startAfter]);
      } else if (startAfter is List<Object?>) {
        query = query.startAfter(startAfter);
      }
      if (limit != null) {
        query = query.limit(limit);
      }
      final snapshot = await query.get();
      return _rowsOf(snapshot);
    });
  }

  Query<Map<String, dynamic>> _filtered(
    Query<Map<String, dynamic>> query,
    Map<String, Object?>? where,
  ) {
    var filtered = query;
    final filters = where?.entries ?? const <MapEntry<String, Object?>>[];
    for (final entry in filters) {
      filtered = entry.value == null
          ? filtered.where(entry.key, isNull: true)
          : filtered.where(_fieldOf(entry), isEqualTo: entry.value);
    }
    return filtered;
  }

  /// `isEqualTo: null` adds no condition in the SDK, so a `null` filter value
  /// must go through `isNull` to actually filter anything.
  Object _fieldOf(MapEntry<String, Object?> entry) =>
      entry.key == idField && entry.value is String
      ? FieldPath.documentId
      : entry.key;

  List<Map<String, dynamic>> _rowsOf(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => snapshot.docs
      .map((doc) => <String, dynamic>{idField: doc.id, ...doc.data()})
      .toList(growable: false);

  Future<k.IResult<Map<String, dynamic>?, k.IFailure>> fetchById({
    required String collection,
    required String id,
  }) => _guard(collection, () async {
    final doc = await _firestore.collection(collection).doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return <String, dynamic>{idField: doc.id, ...data};
  });

  Future<k.IResult<Map<String, dynamic>, k.IFailure>> upsert({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
    bool merge = true,
  }) => _guard(collection, () async {
    await _firestore
        .collection(collection)
        .doc(id)
        .set(data, SetOptions(merge: merge));
    return <String, dynamic>{idField: id, ...data};
  });

  Future<k.IResult<void, k.IFailure>> deleteById({
    required String collection,
    required String id,
  }) => _guard(collection, () async {
    await _firestore.collection(collection).doc(id).delete();
  });

  Future<k.IResult<List<Map<String, dynamic>>, k.IFailure>> fetchUpdatedSince({
    required String collection,
    required DateTime since,
    String updatedAtField = 'updated_at',
  }) => _guard(collection, () async {
    final snapshot = await _firestore
        .collection(collection)
        .where(
          updatedAtField,
          isGreaterThanOrEqualTo: since.toUtc().toIso8601String(),
        )
        .get();
    return _rowsOf(snapshot);
  });
}
