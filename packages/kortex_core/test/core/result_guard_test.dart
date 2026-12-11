import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart';

void main() {
  group('ResultGuard.run', () {
    test('wraps the value in Success', () async {
      final result = await ResultGuard.run(() async => 42);

      expect(result.getOrNull(), 42);
    });

    test('passes a thrown IFailure through untouched', () async {
      const failure = NotFoundFailure('missing');

      final result = await ResultGuard.run<int>(() async => throw failure);

      expect(result.getOrNullFailure(), same(failure));
    });

    test('falls back to UnexpectedFailure keeping error and stack', () async {
      final boom = StateError('boom');

      final result = await ResultGuard.run<int>(() async => throw boom);

      final failure = result.getOrNullFailure();
      expect(failure, isA<UnexpectedFailure>());
      final unexpected = failure! as UnexpectedFailure;
      expect(unexpected.error, same(boom));
      expect(unexpected.stackTrace.toString(), isNotEmpty);
    });

    test('uses the first mapper that recognises the error', () async {
      IFailure? never(Object error, StackTrace stackTrace) => null;
      IFailure? conflict(Object error, StackTrace stackTrace) =>
          error is FormatException
          ? ConflictFailure('dup', FailureCause(error, stackTrace))
          : null;

      final result = await ResultGuard.run<int>(
        () async => throw const FormatException('x'),
        mappers: [never, conflict],
      );

      final failure = result.getOrNullFailure();
      expect(failure, isA<ConflictFailure>());
      expect(failure!.originalError, isA<FormatException>());
    });

    test('keeps the original StackTrace on mapped failures', () async {
      IFailure? mapper(Object error, StackTrace stackTrace) =>
          InfrastructureFailure('mapped', FailureCause(error, stackTrace));

      final result = await ResultGuard.run<int>(
        () async => throw StateError('x'),
        mappers: [mapper],
      );

      final failure = result.getOrNullFailure()!;
      expect(failure.stackTrace, isNotNull);
      expect(failure.stackTrace.toString(), contains('result_guard_test'));
    });

    test('falls back when no mapper matches', () async {
      IFailure? never(Object error, StackTrace stackTrace) => null;

      final result = await ResultGuard.run<int>(
        () async => throw StateError('x'),
        mappers: [never],
      );

      expect(result.getOrNullFailure(), isA<UnexpectedFailure>());
    });

    test('prefixes the fallback message with the context', () async {
      final result = await ResultGuard.run<int>(
        () async => throw StateError('x'),
        context: 'Orders',
      );

      expect(result.getOrNullFailure()!.message, startsWith('Orders: '));
    });
  });

  group('ResultGuard.runSync', () {
    test('captures a synchronous throw', () {
      final result = ResultGuard.runSync<int>(() => throw StateError('x'));

      expect(result.getOrNullFailure(), isA<UnexpectedFailure>());
    });

    test('returns Success for a value', () {
      expect(ResultGuard.runSync(() => 7).getOrNull(), 7);
    });
  });
}
