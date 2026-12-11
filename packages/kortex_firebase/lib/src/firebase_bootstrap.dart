import 'package:firebase_core/firebase_core.dart';
import 'package:kortex_core/kortex_core.dart' as k;

import 'firebase_failure_mapper.dart';

abstract final class FirebaseBootstrap {
  static Future<k.IResult<bool, k.IFailure>> initialize({
    FirebaseOptions? options,
    String? name,
  }) {
    return k.ResultGuard.run(
      () async {
        await Firebase.initializeApp(name: name, options: options);
        return true;
      },
      mappers: const [FirebaseFailureMapper.map],
      context: 'FirebaseBootstrap',
    );
  }
}
