# kortex_supabase

Adaptadores Kortex para Supabase (Auth, PostgREST e Sync incremental).

## Componentes

- `SupabaseBootstrap`: inicializa o `Supabase` de forma segura (retornando `bool` em caso de falha ou configuração ausente) e expõe `SupabaseBootstrap.client`.
- `SupabaseAuthAdapter`: implementa autenticação (`signIn`, `signUp`, `signOut`, sessão atual e stream de estado) sobre o cliente Supabase.
- `SupabasePostgrestAdapter`: encapsula operações CRUD e consultas tipadas no PostgREST usando os contratos de `kortex_core`.
- `SupabaseIncrementalSync`: sincronização incremental baseada em cursor temporal (`updated_at`) com suporte a pull/push determinístico.

## Uso

```dart
import 'package:kortex_supabase/kortex_supabase.dart';

Future<void> main() async {
  final ok = await SupabaseBootstrap.initialize(
    url: 'https://your-project.supabase.co',
    publishableKey: 'your-publishable-key',
  );
  if (!ok) return;

  final client = SupabaseBootstrap.client;
  final auth = SupabaseAuthAdapter(client);
  await auth.signIn(email: 'user@example.com', password: 'secret');

  final postgrest = SupabasePostgrestAdapter(client);
  final sync = SupabaseIncrementalSync(postgrest);
}
```
