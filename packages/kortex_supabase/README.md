# kortex_supabase

Kortex adapters for Supabase (Auth, PostgREST, and incremental sync).

## Components

- `SupabaseBootstrap`: safely initializes `Supabase` (returning `bool` on failure or missing configuration) and exposes `SupabaseBootstrap.client`.
- `SupabaseAuthAdapter`: implements authentication (`signIn`, `signUp`, `signOut`, current session, and state stream) over the Supabase client.
- `SupabasePostgrestAdapter`: wraps CRUD operations and typed queries in PostgREST using `kortex_core` contracts.
- `SupabaseIncrementalSync`: incremental synchronization based on a temporal cursor (`updated_at`) with deterministic pull/push support.

## Usage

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
