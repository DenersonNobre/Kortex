import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_state/src/reactive/reactive.dart';

final class _TestController extends IKortexController with KortexEnsureLoaded {
  int loadCalls = 0;

  Future<void> load() async {
    loadCalls += 1;
  }

  Future<void> ensureLoaded() => runOnce(load);
}

void main() {
  group('KortexEnsureLoaded', () {
    test('runs load only once across multiple ensureLoaded calls', () async {
      final controller = _TestController();
      await controller.ensureLoaded();
      await controller.ensureLoaded();
      await controller.ensureLoaded();
      expect(controller.loadCalls, 1);
      controller.dispose();
    });
  });
}
