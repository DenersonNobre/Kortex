import 'package:kortex_core/kortex_core.dart' as k;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_failure_mapper.dart';

abstract final class SupabaseBootstrap {
  static Future<k.IResult<bool, k.IFailure>> initialize({
    required String url,
    required String publishableKey,
  }) {
    if (url.isEmpty || publishableKey.isEmpty) {
      return Future.value(
        const k.Failure(
          k.ValidationFailure(
            'Supabase url and publishableKey must not be empty.',
          ),
        ),
      );
    }
    return k.ResultGuard.run(
      () async {
        await Supabase.initialize(url: url, publishableKey: publishableKey);
        return true;
      },
      mappers: const [SupabaseFailureMapper.map],
      context: 'SupabaseBootstrap',
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
