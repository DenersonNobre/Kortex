# kortex_firebase

Kortex adapters for Firebase (Auth, Cloud Firestore, and incremental sync).

## Components

- `FirebaseBootstrap`: safely initializes `Firebase` and exposes access to `FirebaseApp`.
- `FirebaseAuthAdapter`: implements authentication (`currentUserId`, `signIn`, `signUp`, `signOut`) over `FirebaseAuth` returning `IResult<..., String>`.
- `FirestoreAdapter`: wraps CRUD operations (`fetchAll`, `fetchById`, `upsert`, `deleteById`, `fetchUpdatedSince`) over `FirebaseFirestore` using `kortex_core` contracts.
- `FirebaseIncrementalSync`: incremental synchronization based on a temporal cursor (`updated_at`) with deterministic pull/push support.

## Usage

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
