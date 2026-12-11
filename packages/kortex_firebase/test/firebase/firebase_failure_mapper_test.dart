import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

IFailure? _map(Object error) =>
    FirebaseFailureMapper.map(error, StackTrace.current);

FirebaseException _fs(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code, message: 'm');

void main() {
  group('Firestore codes', () {
    const cases = <String, String>{
      'permission-denied': FailureCode.unauthorized,
      'unauthenticated': FailureCode.unauthorized,
      'not-found': FailureCode.notFound,
      'already-exists': FailureCode.conflict,
      'aborted': FailureCode.conflict,
      'failed-precondition': FailureCode.conflict,
      'invalid-argument': FailureCode.validation,
      'out-of-range': FailureCode.validation,
      'deadline-exceeded': FailureCode.timeout,
      'unavailable': FailureCode.infrastructure,
      'resource-exhausted': FailureCode.infrastructure,
      'internal': FailureCode.infrastructure,
      'cancelled': FailureCode.infrastructure,
      'something-new': FailureCode.infrastructure,
    };

    cases.forEach((code, expected) {
      test('$code -> $expected', () {
        expect(_map(_fs(code))!.code, expected);
      });
    });

    test('keeps message, cause and stack trace', () {
      final error = _fs('permission-denied');
      final stack = StackTrace.current;

      final failure = FirebaseFailureMapper.map(error, stack)!;

      expect(failure.message, contains('Firestore'));
      expect(failure.originalError, same(error));
      expect(failure.stackTrace, same(stack));
    });
  });

  group('FirebaseAuthException', () {
    const cases = <String, String>{
      'wrong-password': FailureCode.unauthorized,
      'invalid-credential': FailureCode.unauthorized,
      'user-not-found': FailureCode.unauthorized,
      'user-disabled': FailureCode.unauthorized,
      'email-already-in-use': FailureCode.conflict,
      'weak-password': FailureCode.validation,
      'invalid-email': FailureCode.validation,
      'network-request-failed': FailureCode.infrastructure,
      'too-many-requests': FailureCode.infrastructure,
    };

    cases.forEach((code, expected) {
      test('$code -> $expected', () {
        expect(_map(FirebaseAuthException(code: code))!.code, expected);
      });
    });
  });

  test('unrelated errors are not mapped', () {
    expect(_map(StateError('x')), isNull);
  });
}
