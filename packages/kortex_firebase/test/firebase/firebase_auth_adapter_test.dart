import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;

  @override
  String get uid => _uid;
}

class _FakeUserCredential extends Fake implements UserCredential {
  _FakeUserCredential(this._user);
  final User? _user;

  @override
  User? get user => _user;
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  User? fakeCurrentUser;
  bool throwAuthError = false;
  bool throwGenericError = false;
  bool signedOut = false;

  @override
  User? get currentUser => fakeCurrentUser;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (throwAuthError) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Credenciais inválidas',
      );
    }
    if (throwGenericError) {
      throw StateError('Falha inesperada');
    }
    final user = _FakeUser('uid-123');
    fakeCurrentUser = user;
    return _FakeUserCredential(user);
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (throwAuthError) {
      throw FirebaseAuthException(
        code: 'email-already-in-use',
        message: 'Email já cadastrado',
      );
    }
    final user = _FakeUser('uid-456');
    fakeCurrentUser = user;
    return _FakeUserCredential(user);
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
    fakeCurrentUser = null;
  }
}

void main() {
  group('FirebaseAuthAdapter', () {
    test('signIn retorna Success com uid e atualiza currentUserId', () async {
      final auth = _FakeFirebaseAuth();
      final adapter = FirebaseAuthAdapter(auth);

      expect(adapter.currentUserId, isNull);
      final result = await adapter.signIn(email: 'a@b.com', password: '123');

      final IAuthPort port = adapter;
      expect(port, isA<IAuthPort>());
      expect(result, isA<Success<String, IFailure>>());
      expect((result as Success<String, IFailure>).value, 'uid-123');
      expect(adapter.currentUserId, 'uid-123');
    });

    test('signIn trata FirebaseAuthException como Failure', () async {
      final auth = _FakeFirebaseAuth()..throwAuthError = true;
      final adapter = FirebaseAuthAdapter(auth);

      final result = await adapter.signIn(email: 'a@b.com', password: 'wrong');

      expect(result, isA<Failure<String, IFailure>>());
      expect(
        (result as Failure<String, IFailure>).value.message,
        contains('Credenciais inválidas'),
      );
    });

    test('signIn trata exceção genérica como Failure', () async {
      final auth = _FakeFirebaseAuth()..throwGenericError = true;
      final adapter = FirebaseAuthAdapter(auth);

      final result = await adapter.signIn(email: 'a@b.com', password: '123');

      expect(result, isA<Failure<String, IFailure>>());
    });

    test('signUp retorna Success e signOut limpa sessão', () async {
      final auth = _FakeFirebaseAuth();
      final adapter = FirebaseAuthAdapter(auth);

      final result = await adapter.signUp(email: 'new@b.com', password: '123');
      expect((result as Success<String, IFailure>).value, 'uid-456');

      await adapter.signOut();
      expect(auth.signedOut, isTrue);
      expect(adapter.currentUserId, isNull);
    });
  });
}
