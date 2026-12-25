import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import 'routes/app_router.dart';
import 'themes/app_theme.dart';

const _logFile = String.fromEnvironment('LOG_FILE');

/// Application composition root and startup sequence for the visits POC.
abstract final class AppBootstrap {
  /// Initializes logging, error handling, and launches the app.
  static void run() {
    _setupLogging();
    LogManager.scope('App').info('Iniciando POC Kortex');
    runApp(buildRoot());
  }

  /// Builds the root widget with router scope.
  static Widget buildRoot({KortexRouter? router}) {
    final appRouter = router ?? AppRouter.createRouter();
    return KortexScope(
      providers: [KortexProvider<KortexRouter>(create: (_) => appRouter)],
      child: Builder(
        builder: (context) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: context.readKortex<KortexRouter>().goRouter,
        ),
      ),
    );
  }

  static void _setupLogging() {
    final consoleSink = FormattedLogSink(
      debugPrint,
      formatter: const AnsiTextLogFormatter(),
      threshold: kDebugMode ? LogLevel.debug : LogLevel.info,
    );

    final ILogSink sink = _logFile.isEmpty
        ? consoleSink
        : FunctionLogSink(
            (entry) {
              consoleSink.write(entry);
              FileLogSink(File(_logFile)).write(entry);
            },
          );

    LogManager.configure(
      threshold: kDebugMode ? LogLevel.debug : LogLevel.info,
      sink: sink,
    );

    final logger = LogManager.scope('FlutterError');
    final prevFlutterError = FlutterError.onError;

    FlutterError.onError = (details) {
      logger.error(
        details.exceptionAsString(),
        error: details.exception,
        stackTrace: details.stack,
      );
      prevFlutterError?.call(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      logger.fatal(
        'Erro nao tratado na plataforma',
        error: error,
        stackTrace: stack,
      );
      return false;
    };
  }
}
