import 'package:kortex_supabase/kortex_supabase.dart';

Future<void> main() async {
  final ok = await SupabaseBootstrap.initialize(
    url: '',
    publishableKey: '',
  );
  if (!ok) return;

  final auth = SupabaseAuthAdapter(SupabaseBootstrap.client);
  await auth.signIn(email: 'user@example.com', password: 'secret');
}
