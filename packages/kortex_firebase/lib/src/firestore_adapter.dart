import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kortex_core/kortex_core.dart' as k;

final class FirestoreAdapter {
  const FirestoreAdapter(this._firestore);

  /// Map key that carries the Firestore document id in every returned row.
  static const String idField = 'id';

  final FirebaseFirestore _firestore;

  /// Fetches the rows of [collection], letting Firestore apply [where] and
  /// [limit] before any document is transmitted.
  ///
  /// [where] holds `field -> value` equality filters combined with AND. A
  /// `null` value selects the documents whose field is null. A [String] value
  /// for [idField] is matched against the document id, so rows that do not
  /// store the field are found as well; every other value is sent as given and
  /// must be of a type Firestore supports.
  ///
  /// [limit] caps how many documents are read. Zero returns an empty list
  /// without reading, and a negative value is rejected.
  Future<k.IResult<List<Map<String, dynamic>>, String>> fetchAll({
    required String collection,
    Map<String, Object?>? where,
    int? limit,
  }) async {
    if (limit != null && limit < 0) {
      return const k.Failure('limit must be greater than or equal to zero');
    }
    if (limit == 0) {
      return k.Success(const <Map<String, dynamic>>[]);
    }
    try {
      var query = _filtered(_firestore.collection(collection), where);
      if (limit != null) {
        query = query.limit(limit);
      }
      final snapshot = await query.get();
      return k.Success(_rowsOf(snapshot));
    } on FirebaseException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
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

  Future<k.IResult<Map<String, dynamic>?, String>> fetchById({
    required String collection,
    required String id,
  }) async {
    try {
      final doc = await _firestore.collection(collection).doc(id).get();
      if (!doc.exists) {
        return const k.Success(null);
      }
      final data = doc.data();
      if (data == null) {
        return const k.Success(null);
      }
      return k.Success(<String, dynamic>{idField: doc.id, ...data});
    } on FirebaseException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<Map<String, dynamic>, String>> upsert({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
    bool merge = true,
  }) async {
    try {
      await _firestore
          .collection(collection)
          .doc(id)
          .set(data, SetOptions(merge: merge));
      return k.Success(<String, dynamic>{idField: id, ...data});
    } on FirebaseException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<void, String>> deleteById({
    required String collection,
    required String id,
  }) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
      return const k.Success(null);
    } on FirebaseException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<List<Map<String, dynamic>>, String>> fetchUpdatedSince({
    required String collection,
    required DateTime since,
    String updatedAtField = 'updated_at',
  }) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where(
            updatedAtField,
            isGreaterThanOrEqualTo: since.toUtc().toIso8601String(),
          )
          .get();
      final rows = snapshot.docs
          .map((doc) => <String, dynamic>{idField: doc.id, ...doc.data()})
          .toList(growable: false);
      return k.Success(rows);
    } on FirebaseException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }
}
