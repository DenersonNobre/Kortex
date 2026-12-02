import 'package:firebase_auth/firebase_auth.dart';
import 'package:kortex_core/kortex_core.dart' as k;

final class FirebaseAuthAdapter {
  const FirebaseAuthAdapter(this._auth);

  final FirebaseAuth _auth;

  String? get currentUserId => _auth.currentUser?.uid;

  Stream<String?> get onAuthStateChanged =>
      _auth.authStateChanges().map((u) => u?.uid);

  Future<k.IResult<String, String>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        return const k.Failure('User not returned.');
      }
      return k.Success(uid);
    } on FirebaseAuthException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<String, String>> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        return const k.Failure('User not returned.');
      }
      return k.Success(uid);
    } on FirebaseAuthException catch (e) {
      return k.Failure(e.message ?? e.code);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<void> signOut() => _auth.signOut();
}
