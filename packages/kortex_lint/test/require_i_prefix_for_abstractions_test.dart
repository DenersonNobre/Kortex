import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:kortex_lint/src/rules/require_i_prefix_for_abstractions.dart';
import 'package:test/test.dart';

void main() {
  group('RequireIPrefixForAbstractions', () {
    test('flags public abstract class without I prefix', () {
      const source = '''
abstract class ClientRepository {}
''';
      final result = parseString(content: source);
      final violations = RequireIPrefixForAbstractions.findViolations(
        result.unit,
      );
      expect(violations, hasLength(1));
    });

    test('flags public abstract interface class without I prefix', () {
      const source = '''
abstract interface class UseCase {}
''';
      final result = parseString(content: source);
      final violations = RequireIPrefixForAbstractions.findViolations(
        result.unit,
      );
      expect(violations, hasLength(1));
    });

    test(
      'flags InMemory-like abstract class where I is not followed by uppercase',
      () {
        const source = '''
abstract class InMemoryStore {}
''';
        final result = parseString(content: source);
        final violations = RequireIPrefixForAbstractions.findViolations(
          result.unit,
        );
        expect(violations, hasLength(1));
      },
    );

    test('allows public abstract class with I prefix', () {
      const source = '''
abstract class IClientRepository {}
abstract interface class IKortexUseCases {}
''';
      final result = parseString(content: source);
      final violations = RequireIPrefixForAbstractions.findViolations(
        result.unit,
      );
      expect(violations, isEmpty);
    });

    test('ignores private abstract classes and concrete classes', () {
      const source = '''
abstract class _InternalBase {}
class ConcreteRepository {}
''';
      final result = parseString(content: source);
      final violations = RequireIPrefixForAbstractions.findViolations(
        result.unit,
      );
      expect(violations, isEmpty);
    });
  });
}
