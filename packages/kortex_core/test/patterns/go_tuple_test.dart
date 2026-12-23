import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart';

void main() {
  group('Go tuple & GoResultX', () {
    test('Success converts to (value, null)', () {
      const IResult<int, String> result = Success(7);
      final (value, failure) = result.toGo();
      expect(value, 7);
      expect(failure, isNull);
    });

    test('Failure converts to (null, failure)', () {
      const IResult<int, String> result = Failure('invalid');
      final (value, failure) = result.toGo();
      expect(value, isNull);
      expect(failure, 'invalid');
    });
  });
}
