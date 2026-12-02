# kortex_firebase

Adaptadores Kortex para Firebase (Auth, Cloud Firestore e Sync incremental).

## Componentes

- `FirebaseBootstrap`: inicializa o `Firebase` de forma segura e expõe acesso ao `FirebaseApp`.
- `FirebaseAuthAdapter`: implementa autenticação (`currentUserId`, `signIn`, `signUp`, `signOut`) sobre `FirebaseAuth` retornando `IResult<..., String>`.
- `FirestoreAdapter`: encapsula operações CRUD (`fetchAll`, `fetchById`, `upsert`, `deleteById`, `fetchUpdatedSince`) sobre `FirebaseFirestore` usando os contratos de `kortex_core`.
- `FirebaseIncrementalSync`: sincronização incremental baseada em cursor temporal (`updated_at`) com suporte a pull/push determinístico.

## Uso

```dart
import 'package:kortex_firebase/kortex_firebase.dart';

Future<void> main() async {
  await FirebaseBootstrap.initialize();

  final auth = FirebaseAuthAdapter(FirebaseAuth.instance);
  await auth.signIn(email: 'user@example.com', password: 'secret');

  final firestore = FirestoreAdapter(FirebaseFirestore.instance);
  final sync = FirebaseIncrementalSync(firestore, myCursorStore);
}
```
