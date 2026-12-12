String coreTemplate() => '''
/// Central core utilities barrel for the application.
library;

export 'device/device_orientation.dart';
''';

String deviceOrientationTemplate() => '''
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Locks portrait orientation on phone-sized screens while keeping tablets/desktop free.
Future<void> configurePreferredOrientations({
  double phoneBreakpoint = 600,
}) async {
  if (kIsWeb) {
    return;
  }
  final view = PlatformDispatcher.instance.views.first;
  final logicalSize = view.physicalSize / view.devicePixelRatio;
  if (logicalSize.shortestSide < phoneBreakpoint) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
}
''';
