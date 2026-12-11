String controllerTemplate(String pascal) =>
    '''
import 'package:kortex_lib/kortex_lib.dart';

class ${pascal}Controller extends IKortexController {
  final count = kortexSignal<int>(0);

  ${pascal}Controller() {
    autoDispose(count);
  }
}
''';
