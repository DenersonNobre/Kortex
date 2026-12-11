import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:kortex_core/kortex_core.dart';

/// Translates Firebase errors into semantic [IFailure]s.
///
/// Plug it into [ResultGuard] as a [FailureMapper]. Every produced failure
/// keeps the original error and `StackTrace` in a [FailureCause].
abstract final class FirebaseFailureMapper {
  static const _unauthorized = {'permission-denied', 'unauthenticated'};
  static const _conflict = {'already-exists', 'aborted', 'failed-precondition'};
  static const _validation = {'invalid-argument', 'out-of-range'};
  static const _timeout = {'deadline-exceeded'};

  static const _authUnauthorized = {
    'wrong-password',
    'invalid-credential',
    'user-not-found',
    'user-disabled',
    'requires-recent-login',
  };
  static const _authConflict = {
    'email-already-in-use',
    'credential-already-in-use',
    'account-exists-with-different-credential',
  };
  static const _authValidation = {
    'weak-password',
    'invalid-email',
    'missing-password',
    'missing-email',
  };

  /// Returns the semantic failure for [error], or `null` when unrecognised.
  static IFailure? map(Object error, StackTrace stackTrace, {String? context}) {
    final cause = FailureCause(error, stackTrace);
    return switch (error) {
      FirebaseAuthException() => _auth(
        error,
        cause,
        context ?? 'Firebase auth',
      ),
      FirebaseException() => _firestore(error, cause, context ?? 'Firestore'),
      _ => null,
    };
  }

  static IFailure _firestore(
    FirebaseException error,
    FailureCause cause,
    String scope,
  ) {
    final code = error.code;
    final message = '$scope: ${error.message ?? code}';
    if (_unauthorized.contains(code)) {
      return UnauthorizedFailure(message, cause);
    }
    if (code == 'not-found') return NotFoundFailure(message, cause);
    if (_conflict.contains(code)) return ConflictFailure(message, cause);
    if (_validation.contains(code)) return ValidationFailure(message, cause);
    if (_timeout.contains(code)) return TimeoutFailure(message, cause);
    return InfrastructureFailure(message, cause);
  }

  static IFailure _auth(
    FirebaseAuthException error,
    FailureCause cause,
    String scope,
  ) {
    final code = error.code;
    final message = '$scope: ${error.message ?? code}';
    if (_authUnauthorized.contains(code)) {
      return UnauthorizedFailure(message, cause);
    }
    if (_authConflict.contains(code)) return ConflictFailure(message, cause);
    if (_authValidation.contains(code)) {
      return ValidationFailure(message, cause);
    }
    return InfrastructureFailure(message, cause);
  }
}
