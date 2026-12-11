import 'package:kortex_core/kortex_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Translates Supabase errors into semantic [IFailure]s.
///
/// Plug it into [ResultGuard] as a [FailureMapper]. Every produced failure
/// keeps the original error and `StackTrace` in a [FailureCause].
abstract final class SupabaseFailureMapper {
  static const _conflict = {'23505', '23503', '40001', '40P01'};
  static const _validation = {
    '23502',
    '23514',
    '22P02',
    '22001',
    '22003',
    'PGRST100',
    'PGRST102',
    'PGRST103',
  };
  static const _unauthorized = {'42501', 'PGRST301', 'PGRST302'};
  static const _notFound = {'PGRST116'};
  static const _timeout = {'57014'};

  static const _authConflict = {'user_already_exists', 'email_exists'};
  static const _authValidation = {'weak_password', 'validation_failed'};
  static const _authUnauthorized = {
    'invalid_credentials',
    'email_not_confirmed',
    'user_banned',
    'session_not_found',
  };

  /// Returns the semantic failure for [error], or `null` when unrecognised.
  static IFailure? map(Object error, StackTrace stackTrace, {String? context}) {
    final scope = context ?? 'Supabase';
    final cause = FailureCause(error, stackTrace);
    return switch (error) {
      PostgrestException() => _postgrest(error, cause, scope),
      AuthRetryableFetchException() => InfrastructureFailure(
        '$scope auth: ${error.message}',
        cause,
      ),
      AuthException() => _auth(error, cause, scope),
      _ when _isTransport(error) => InfrastructureFailure(
        '$scope transport: $error',
        cause,
      ),
      _ => null,
    };
  }

  static IFailure _postgrest(
    PostgrestException error,
    FailureCause cause,
    String scope,
  ) {
    final code = error.code;
    final message = '$scope: ${error.message}';
    if (_conflict.contains(code)) return ConflictFailure(message, cause);
    if (_validation.contains(code)) return ValidationFailure(message, cause);
    if (_unauthorized.contains(code)) {
      return UnauthorizedFailure(message, cause);
    }
    if (_notFound.contains(code)) return NotFoundFailure(message, cause);
    if (_timeout.contains(code)) return TimeoutFailure(message, cause);
    return InfrastructureFailure(message, cause);
  }

  static IFailure _auth(AuthException error, FailureCause cause, String scope) {
    final code = error.code;
    final message = '$scope auth: ${error.message}';
    if (_authConflict.contains(code)) return ConflictFailure(message, cause);
    if (_authValidation.contains(code)) {
      return ValidationFailure(message, cause);
    }
    if (_authUnauthorized.contains(code)) {
      return UnauthorizedFailure(message, cause);
    }
    return switch (error.statusCode) {
      '401' || '403' => UnauthorizedFailure(message, cause),
      '400' || '422' => ValidationFailure(message, cause),
      _ => InfrastructureFailure(message, cause),
    };
  }

  /// `dart:io`/`http` transport errors, matched by name to stay web-safe.
  static bool _isTransport(Object error) => const {
    'SocketException',
    'ClientException',
    'HandshakeException',
  }.contains(error.runtimeType.toString());
}
