import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_supabase/kortex_supabase.dart';

void main() {
  test('SupabaseBootstrap.initialize rejects empty url or key', () async {
    final emptyUrl = await SupabaseBootstrap.initialize(
      url: '',
      publishableKey: 'key',
    );
    expect(emptyUrl.getOrNullFailure(), isA<ValidationFailure>());

    final emptyKey = await SupabaseBootstrap.initialize(
      url: 'https://example.supabase.co',
      publishableKey: '',
    );
    expect(emptyKey.getOrNullFailure(), isA<ValidationFailure>());
  });
}
