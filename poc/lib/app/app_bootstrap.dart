/// App bootstrap: initializes logging and runs the application.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/clients/clients_context.dart';
import '../modules/clients/data/client_store.dart';
import '../modules/session/data/session_provider.dart';
import '../modules/session/domain/session.dart';
import '../modules/visits/data/visit_store.dart';
import '../modules/visits/visits_context.dart';
import 'routes/app_router.dart';
import 'themes/app_theme.dart';

const _logFile = String.fromEnvironment('LOG_FILE');

class VisitsAppModule implements IKortexAppModule {
  VisitsAppModule({required this.router});
  final KortexRouter router;

  @override
  List<KortexProvider<dynamic>> get coreProviders => [
    KortexProvider<KortexRouter>.value(value: router),
    KortexProvider<InMemoryClientStore>(
      create: (_) => InMemoryClientStore(seedDemo: true),
    ),
    KortexProvider<InMemoryVisitStore>(
      create: (_) => InMemoryVisitStore(),
    ),
    KortexProvider<ISessionProvider>(
      create: (_) => InMemorySessionProvider.demo(),
    ),
  ];

  @override
  List<IKortexModule> get modules => [ClientsModule(), VisitsModule()];

  @override
  Widget buildApp(BuildContext context) {
    return MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: context.readKortex<KortexRouter>().goRouter,
    );
  }

  @override
  KortexProvider<T> bind<T extends Object>(
    T Function(IKortexScopeReader scope) create,
  ) {
    return KortexProvider<T>(create: create);
  }
}

/// Bootstraps the application with logging and dependency injection.
abstract final class AppBootstrap {
  /// Initializes logging and runs the visits app.
  static void run() {
    _setupLogging();
    LogManager.scope('App').info('Iniciando POC Kortex');
    runApp(
      KortexApp(module: VisitsAppModule(router: AppRouter.createRouter())),
    );
  }

  /// Builds the root widget for tests with an optional router override.
  @visibleForTesting
  static Widget buildRoot({KortexRouter? router}) {
    final appRouter = router ?? AppRouter.createRouter();
    return KortexApp(module: VisitsAppModule(router: appRouter));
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
