import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kortex_core/kortex_core.dart' as k;

final class FirestoreAdapter {
  const FirestoreAdapter(this._firestore);

  final FirebaseFirestore _firestore;

  Future<k.IResult<List<Map<String, dynamic>>, String>> fetchAll({
    required String collection,
  }) async {
    try {
      final snapshot = await _firestore.collection(collection).get();
      final rows = snapshot.docs
          .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
          .toList(growable: false);
      return k.Success(rows);
    } on FirebaseException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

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
      return k.Success(<String, dynamic>{'id': doc.id, ...data});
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
      return k.Success(<String, dynamic>{'id': id, ...data});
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
          .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
          .toList(growable: false);
      return k.Success(rows);
    } on FirebaseException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }
}
