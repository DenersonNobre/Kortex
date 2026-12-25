String homeControllerTemplate() => '''
import 'package:kortex_state/kortex_state.dart';

/// Controller for the default counter feature in the `home` module.
class HomeController extends IKortexController {
  HomeController() {
    // Automatically dispose reactive signals when the owning KortexScope unmounts.
    autoDispose(counter);
  }

  final counter = KortexSignal<int>(0);

  /// Increments the counter value by one.
  void increment() {
    counter.value++;
  }
}
''';
