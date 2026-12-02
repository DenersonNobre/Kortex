import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseBootstrap {
  static Future<bool> initialize({
    required String url,
    required String publishableKey,
  }) async {
    if (url.isEmpty || publishableKey.isEmpty) {
      return false;
    }
    await Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
    );
    return true;
  }

  static SupabaseClient get client => Supabase.instance.client;
}
