import 'package:kortex_core/kortex_core.dart' as k;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_failure_mapper.dart';

final class SupabaseAuthAdapter implements k.IAuthPort {
  const SupabaseAuthAdapter(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> get onAuthStateChanged =>
      _client.auth.onAuthStateChange.map((e) => e.session?.user.id);

  @override
  Future<k.IResult<String, k.IFailure>> signIn({
    required String email,
    required String password,
  }) => _guard(() async {
    final res = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return _requireUid(res.user?.id);
  });

  @override
  Future<k.IResult<String, k.IFailure>> signUp({
    required String email,
    required String password,
  }) => _guard(() async {
    final res = await _client.auth.signUp(email: email, password: password);
    return _requireUid(res.user?.id);
  });

  @override
  Future<void> signOut() => _client.auth.signOut();

  Future<k.IResult<String, k.IFailure>> _guard(
    Future<String> Function() action,
  ) => k.ResultGuard.run(
    action,
    mappers: const [SupabaseFailureMapper.map],
    context: 'Supabase auth',
  );

  String _requireUid(String? uid) {
    if (uid == null) {
      throw const k.UnauthorizedFailure('User not returned.');
    }
    return uid;
  }
}
