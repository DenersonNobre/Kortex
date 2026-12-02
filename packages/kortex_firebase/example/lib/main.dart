import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

Future<void> main() async {
  await FirebaseBootstrap.initialize();

  final auth = FirebaseAuthAdapter(FirebaseAuth.instance);
  final result = await auth.signIn(
    email: 'user@example.com',
    password: 'secret',
  );
  if (result is Success<String, String>) {
    // Autenticado com uid = result.value
  }

  final firestore = FirestoreAdapter(FirebaseFirestore.instance);
  await firestore.fetchAll(collection: 'tasks');
}
