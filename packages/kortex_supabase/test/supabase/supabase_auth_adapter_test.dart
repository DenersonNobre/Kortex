import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart' as k;
import 'package:kortex_supabase/kortex_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class _FakeGoTrueClient extends Fake implements GoTrueClient {
  User? stubbedUser;
  AuthResponse? signInResponse;
  Object? signInError;
  AuthResponse? signUpResponse;
  Object? signUpError;
  bool signOutCalled = false;
  final StreamController<AuthState> authStateController =
      StreamController<AuthState>.broadcast();

  @override
  Stream<AuthState> get onAuthStateChange => authStateController.stream;

  @override
  User? get currentUser => stubbedUser;

  @override
  Future<AuthResponse> signInWithPassword({
    String? email,
    String? phone,
    required String password,
    String? captchaToken,
  }) async {
    if (signInError != null) throw signInError!;
    return signInResponse ?? AuthResponse();
  }

  @override
  Future<AuthResponse> signUp({
    String? email,
    String? phone,
    required String password,
    String? emailRedirectTo,
    Map<String, dynamic>? data,
    String? captchaToken,
    OtpChannel channel = OtpChannel.sms,
  }) async {
    if (signUpError != null) throw signUpError!;
    return signUpResponse ?? AuthResponse();
  }

  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {
    signOutCalled = true;
  }
}

final class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient(this._auth);

  final GoTrueClient _auth;

  @override
  GoTrueClient get auth => _auth;
}

User _makeUser(String id) => User(
  id: id,
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-01-01T00:00:00Z',
);

void main() {
  late _FakeGoTrueClient auth;
  late SupabaseAuthAdapter adapter;

  setUp(() {
    auth = _FakeGoTrueClient();
    adapter = SupabaseAuthAdapter(_FakeSupabaseClient(auth));
  });

  group('currentUserId', () {
    test('retorna id quando usuário está autenticado', () {
      auth.stubbedUser = _makeUser('uid-123');
      expect(adapter.currentUserId, 'uid-123');
    });

    test('retorna null quando não há usuário autenticado', () {
      auth.stubbedUser = null;
      expect(adapter.currentUserId, isNull);
    });
  });

  group('signIn', () {
    test('retorna Success(uid) quando login sucede com usuário', () async {
      auth.signInResponse = AuthResponse(user: _makeUser('uid-1'));

      final result = await adapter.signIn(email: 'a@b.com', password: 'secret');

      final k.IAuthPort port = adapter;
      expect(port, isA<k.IAuthPort>());
      expect(
        result,
        isA<k.Success<String, k.IFailure>>().having(
          (r) => r.value,
          'value',
          'uid-1',
        ),
      );
    });

    test('retorna Failure quando resposta não contém usuário', () async {
      auth.signInResponse = AuthResponse(user: null);

      final result = await adapter.signIn(email: 'a@b.com', password: 'secret');

      expect(
        result.getOrNullFailure(),
        isA<k.UnauthorizedFailure>().having(
          (f) => f.message,
          'message',
          'User not returned.',
        ),
      );
    });

    test('retorna Failure(e.message) quando AuthException é lançada', () async {
      auth.signInError = const AuthException('Credenciais inválidas');

      final result = await adapter.signIn(email: 'a@b.com', password: 'wrong');

      expect(
        result,
        isA<k.Failure<String, k.IFailure>>().having(
          (r) => r.value.message,
          'message',
          contains('Credenciais inválidas'),
        ),
      );
    });

    test('retorna Failure quando exceção genérica é lançada', () async {
      auth.signInError = StateError('falha de rede');

      final result = await adapter.signIn(email: 'a@b.com', password: 'secret');

      expect(result, isA<k.Failure<String, k.IFailure>>());
      expect(
        (result as k.Failure<String, k.IFailure>).value.message,
        contains('falha de rede'),
      );
    });
  });

  group('signUp', () {
    test('retorna Success(uid) quando cadastro sucede com usuário', () async {
      auth.signUpResponse = AuthResponse(user: _makeUser('uid-2'));

      final result = await adapter.signUp(email: 'a@b.com', password: 'secret');

      expect(
        result,
        isA<k.Success<String, k.IFailure>>().having(
          (r) => r.value,
          'value',
          'uid-2',
        ),
      );
    });

    test('retorna Failure quando resposta não contém usuário', () async {
      auth.signUpResponse = AuthResponse(user: null);

      final result = await adapter.signUp(email: 'a@b.com', password: 'secret');

      expect(
        result.getOrNullFailure(),
        isA<k.UnauthorizedFailure>().having(
          (f) => f.message,
          'message',
          'User not returned.',
        ),
      );
    });

    test('retorna Failure(e.message) quando AuthException é lançada', () async {
      auth.signUpError = const AuthException('Email já cadastrado');

      final result = await adapter.signUp(email: 'a@b.com', password: 'secret');

      expect(
        result,
        isA<k.Failure<String, k.IFailure>>().having(
          (r) => r.value.message,
          'message',
          contains('Email já cadastrado'),
        ),
      );
    });

    test('retorna Failure quando exceção genérica é lançada', () async {
      auth.signUpError = Exception('timeout');

      final result = await adapter.signUp(email: 'a@b.com', password: 'secret');

      expect(result, isA<k.Failure<String, k.IFailure>>());
      expect(
        (result as k.Failure<String, k.IFailure>).value.message,
        contains('timeout'),
      );
    });
  });

  group('signOut', () {
    test('delega para _client.auth.signOut()', () async {
      await adapter.signOut();
      expect(auth.signOutCalled, isTrue);
    });
  });

  group('onAuthStateChanged', () {
    test('mapeia eventos de AuthState para user.id ou null', () async {
      final emitted = <String?>[];
      final sub = adapter.onAuthStateChanged.listen(emitted.add);

      const user = User(
        id: 'user-42',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
      );
      final session = Session(
        accessToken: 'token',
        tokenType: 'bearer',
        user: user,
      );

      auth.authStateController.add(
        AuthState(AuthChangeEvent.signedIn, session),
      );
      auth.authStateController.add(
        const AuthState(AuthChangeEvent.signedOut, null),
      );

      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      await auth.authStateController.close();

      expect(emitted, equals(['user-42', null]));
    });
  });
}
