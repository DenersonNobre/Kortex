import 'package:firebase_core/firebase_core.dart';

abstract final class FirebaseBootstrap {
  static Future<FirebaseApp> initialize({
    FirebaseOptions? options,
    String? name,
  }) {
    return Firebase.initializeApp(
      name: name,
      options: options,
    );
  }
}
