import 'package:firebase_auth/firebase_auth.dart';
import 'package:kortex_core/kortex_core.dart' as k;

import 'firebase_failure_mapper.dart';

final class FirebaseAuthAdapter implements k.IAuthPort {
  const FirebaseAuthAdapter(this._auth);

  final FirebaseAuth _auth;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  Stream<String?> get onAuthStateChanged =>
      _auth.authStateChanges().map((u) => u?.uid);

  @override
  Future<k.IResult<String, k.IFailure>> signIn({
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _requireUid(credential.user?.uid);
  });

  @override
  Future<k.IResult<String, k.IFailure>> signUp({
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _requireUid(credential.user?.uid);
  });

  @override
  Future<void> signOut() => _auth.signOut();

  Future<k.IResult<String, k.IFailure>> _guard(
    Future<String> Function() action,
  ) => k.ResultGuard.run(
    action,
    mappers: const [FirebaseFailureMapper.map],
    context: 'Firebase auth',
  );

  String _requireUid(String? uid) {
    if (uid == null) {
      throw const k.UnauthorizedFailure('User not returned.');
    }
    return uid;
  }
}
