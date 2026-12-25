String appBootstrapTemplate() => '''
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

import '../core/core.dart';
import 'app_controller.dart';

/// Application composition root and startup sequence.
abstract final class AppBootstrap {
  /// Initializes bindings, error handling, device rules, and launches [app].
  static Future<void> run(
    Widget app, {
    AppController? controller,
  }) async {
    WidgetsFlutterBinding.ensureInitialized();

    // Forward framework and uncaught async errors while preserving prior handlers.
    ErrorBoundary.install(
      onError: (Object error, StackTrace? stack, String source) {
        debugPrint('[\$source] \$error');
      },
    );

    // Lock portrait orientation on phone-sized screens before rendering.
    await configurePreferredOrientations();

    runApp(buildRoot(app, controller: controller));
  }

  /// Wraps [app] in the root [KortexScope] providing [AppController].
  static Widget buildRoot(
    Widget app, {
    AppController? controller,
  }) {
    final appController = controller ?? AppController();
    return KortexScope(
      providers: [
        KortexProvider<AppController>.value(value: appController),
      ],
      child: app,
    );
  }
}
''';
