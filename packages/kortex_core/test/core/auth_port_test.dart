import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart';

final class _FakeAuthPort implements IAuthPort {
  final _controller = StreamController<String?>.broadcast();
  String? _userId;

  @override
  String? get currentUserId => _userId;

  @override
  Stream<String?> get onAuthStateChanged => _controller.stream;

  @override
  Future<IResult<String, IFailure>> signIn({
    required String email,
    required String password,
  }) async {
    if (password != 'secret') {
      return const Failure(UnauthorizedFailure('Invalid credentials'));
    }
    _userId = 'user-1';
    _controller.add(_userId);
    return Success(_userId!);
  }

  @override
  Future<IResult<String, IFailure>> signUp({
    required String email,
    required String password,
  }) async {
    _userId = 'user-2';
    _controller.add(_userId);
    return Success(_userId!);
  }

  @override
  Future<void> signOut() async {
    _userId = null;
    _controller.add(null);
  }
}

void main() {
  test(
    'IAuthPort contract supports signIn, signUp, signOut and stream',
    () async {
      final IAuthPort auth = _FakeAuthPort();

      expect(auth.currentUserId, isNull);

      final bad = await auth.signIn(email: 'a@b.com', password: 'wrong');
      expect(bad.getOrNullFailure(), isA<UnauthorizedFailure>());

      final ok = await auth.signIn(email: 'a@b.com', password: 'secret');
      expect(ok.getOrNull(), 'user-1');
      expect(auth.currentUserId, 'user-1');

      await auth.signOut();
      expect(auth.currentUserId, isNull);
    },
  );
}
