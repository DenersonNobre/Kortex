import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_lib/kortex_lib.dart';

void main() {
  test(
    'barrel re-exporta os simbolos dos 7 pacotes do ecossistema Kortex',
    () {
      // kortex_core
      const IResult<int, String> ok = Success(42);
      expect(ok.getOrNull(), 42);

      // kortex_rest / kortex_sqlite
      expect(RestClient, isNotNull);
      expect(Migration, isNotNull);

      // kortex (kortex_state)
      expect(KortexSignal<int>, isNotNull);
      expect(IKortexController, isNotNull);

      // kortex_forms
      expect(KortexForm, isNotNull);
      expect(KortexField<int>, isNotNull);

      // kortex_router
      expect(KortexRouter, isNotNull);
      expect(KortexRoute, isNotNull);

      // kortex_widgets
      expect(AsyncImage, isNotNull);
      expect(NotifierBuilder<int>, isNotNull);
    },
  );
}
