import 'package:kortex_core/kortex_core.dart' as k;
import 'package:supabase_flutter/supabase_flutter.dart';

final class SupabaseAuthAdapter {
  const SupabaseAuthAdapter(this._client);

  final SupabaseClient _client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Stream<String?> get onAuthStateChanged =>
      _client.auth.onAuthStateChange.map((e) => e.session?.user.id);

  Future<k.IResult<String, String>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final uid = res.user?.id;
      if (uid == null) {
        return const k.Failure('User not returned.');
      }
      return k.Success(uid);
    } on AuthException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<k.IResult<String, String>> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email: email,
        password: password,
      );
      final uid = res.user?.id;
      if (uid == null) {
        return const k.Failure('User not returned.');
      }
      return k.Success(uid);
    } on AuthException catch (e) {
      return k.Failure(e.message);
    } catch (e) {
      return k.Failure(e.toString());
    }
  }

  Future<void> signOut() => _client.auth.signOut();
}
