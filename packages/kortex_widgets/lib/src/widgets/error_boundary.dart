import 'package:flutter/foundation.dart';

/// Registers global Flutter and PlatformDispatcher error handlers.
abstract final class ErrorBoundary {
  /// Instala os handlers globais de erro preservando os callbacks anteriores
  /// para não quebrar integrações existentes (ex.: ferramentas de debug/testes).
  static void install({
    required void Function(Object error, StackTrace? stack, String source) onError,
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
      // Retorna true para marcar o erro como tratado quando não há handler prévio,
      // evitando crash silencioso ou encerramento abrupto do isolate.
      return true;
    };
  }
}
