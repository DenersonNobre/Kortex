import 'package:kortex_supabase/kortex_supabase.dart';

Future<void> main() async {
  final ok = await SupabaseBootstrap.initialize(
    url: '',
    publishableKey: '',
  );
  if (!ok) return;

  final auth = SupabaseAuthAdapter(SupabaseBootstrap.client);
  final sub = auth.onAuthStateChanged.listen((uid) {
    // Reage a mudancas de sessao (uid != null quando autenticado).
  });
  await auth.signIn(email: 'user@example.com', password: 'secret');

  final dataSource = _TaskSupabaseDataSource(SupabaseBootstrap.client);
  await dataSource.readAll(null);
  await sub.cancel();
}

final class _TaskSupabaseDataSource extends ISupabaseCrudDataSource {
  _TaskSupabaseDataSource(super.client) : super(resource: 'tasks');
}
