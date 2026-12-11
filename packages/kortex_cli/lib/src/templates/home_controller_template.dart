String homeControllerTemplate() => '''
import 'package:kortex_lib/kortex_lib.dart';

class HomeController extends IKortexController {
  HomeController() {
    autoDispose(counter);
  }

  final counter = KortexSignal<int>(0);

  void increment() {
    counter.value++;
  }
}
''';
