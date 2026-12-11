import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_supabase/kortex_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

IFailure? _map(Object error) =>
    SupabaseFailureMapper.map(error, StackTrace.current);

void main() {
  group('PostgrestException', () {
    const cases = <String, String>{
      '23505': FailureCode.conflict,
      '23503': FailureCode.conflict,
      '40001': FailureCode.conflict,
      '40P01': FailureCode.conflict,
      '23502': FailureCode.validation,
      '23514': FailureCode.validation,
      '22P02': FailureCode.validation,
      'PGRST100': FailureCode.validation,
      'PGRST116': FailureCode.notFound,
      '42501': FailureCode.unauthorized,
      'PGRST301': FailureCode.unauthorized,
      '57014': FailureCode.timeout,
      '08006': FailureCode.infrastructure,
      'PGRST000': FailureCode.infrastructure,
      'XX000': FailureCode.infrastructure,
    };

    cases.forEach((pgCode, expected) {
      test('$pgCode -> $expected', () {
        final failure = _map(PostgrestException(message: 'm', code: pgCode));

        expect(failure!.code, expected);
      });
    });

    test('null code is infrastructure and keeps message and cause', () {
      final error = PostgrestException(message: 'boom');
      final stack = StackTrace.current;

      final failure = SupabaseFailureMapper.map(error, stack)!;

      expect(failure.code, FailureCode.infrastructure);
      expect(failure.message, contains('boom'));
      expect(failure.originalError, same(error));
      expect(failure.stackTrace, same(stack));
    });
  });

  group('AuthException', () {
    test('invalid_credentials is unauthorized', () {
      final failure = _map(
        const AuthApiException(
          'Invalid login credentials',
          statusCode: '400',
          code: 'invalid_credentials',
        ),
      );

      expect(failure, isA<UnauthorizedFailure>());
    });

    test('user_already_exists is conflict', () {
      final failure = _map(
        const AuthApiException(
          'exists',
          statusCode: '422',
          code: 'user_already_exists',
        ),
      );

      expect(failure, isA<ConflictFailure>());
    });

    test('weak_password is validation', () {
      final failure = _map(
        const AuthApiException(
          'weak',
          statusCode: '422',
          code: 'weak_password',
        ),
      );

      expect(failure, isA<ValidationFailure>());
    });

    test('401 without code is unauthorized', () {
      expect(
        _map(const AuthException('no', statusCode: '401')),
        isA<UnauthorizedFailure>(),
      );
    });

    test('retryable fetch is infrastructure', () {
      expect(_map(AuthRetryableFetchException()), isA<InfrastructureFailure>());
    });

    test('rate limit is infrastructure', () {
      final failure = _map(
        const AuthApiException(
          'slow down',
          statusCode: '429',
          code: 'over_request_rate_limit',
        ),
      );

      expect(failure, isA<InfrastructureFailure>());
    });
  });

  test('unrelated errors are not mapped', () {
    expect(_map(StateError('x')), isNull);
  });
}
