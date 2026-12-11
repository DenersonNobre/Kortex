import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_firebase/kortex_firebase.dart';

void main() {
  test(
    'FirebaseBootstrap.initialize returns IResult<bool, IFailure>',
    () async {
      final result = await FirebaseBootstrap.initialize();
      expect(result, isA<IResult<bool, IFailure>>());
    },
  );
}
