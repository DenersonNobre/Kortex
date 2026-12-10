import 'package:flutter/foundation.dart';

/// Registers global Flutter and PlatformDispatcher error handlers.
abstract final class ErrorBoundary {
  /// Installs global error handlers while preserving previous callbacks
  /// so existing integrations (e.g., debug/test tools) are not broken.
  static void install({
    required void Function(Object error, StackTrace? stack, String source)
    onError,
  }) {
    final FlutterExceptionHandler? previousFlutterError = FlutterError.onError;
    final bool Function(Object, StackTrace)? previousPlatformError =
        PlatformDispatcher.instance.onError;

    FlutterError.onError = (FlutterErrorDetails details) {
      onError(details.exception, details.stack, 'flutter_error');
      previousFlutterError?.call(details);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      onError(error, stack, 'platform_dispatcher');
      if (previousPlatformError != null) {
        return previousPlatformError(error, stack);
      }
      // Returns true to mark the error as handled when there is no prior handler,
      // preventing silent crashes or abrupt isolate termination.
      return true;
    };
  }
}
