import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_supabase/kortex_supabase.dart';

void main() {
  group('SupabaseBootstrap.initialize', () {
    test('retorna false quando url está vazia', () async {
      final result = await SupabaseBootstrap.initialize(
        url: '',
        publishableKey: 'pk_test_123',
      );
      expect(result.getOrNullFailure(), isA<ValidationFailure>());
    });

    test('retorna false quando publishableKey está vazia', () async {
      final result = await SupabaseBootstrap.initialize(
        url: 'https://example.supabase.co',
        publishableKey: '',
      );
      expect(result.getOrNullFailure(), isA<ValidationFailure>());
    });

    test('retorna false quando url e publishableKey estão vazias', () async {
      final result = await SupabaseBootstrap.initialize(
        url: '',
        publishableKey: '',
      );
      expect(result.getOrNullFailure(), isA<ValidationFailure>());
    });
  });
}
