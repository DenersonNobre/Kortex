# kortex_supabase

Adaptadores Kortex para Supabase (Auth, PostgREST e Sync incremental).

## Uso

```dart
import 'package:kortex_supabase/kortex_supabase.dart';

Future<void> main() async {
  final ok = await SupabaseBootstrap.initialize(
    url: 'https://your-project.supabase.co',
    publishableKey: 'your-publishable-key',
  );
  if (!ok) return;

  final auth = SupabaseAuthAdapter(SupabaseBootstrap.client);
  await auth.signIn(email: 'user@example.com', password: 'secret');
}
```
