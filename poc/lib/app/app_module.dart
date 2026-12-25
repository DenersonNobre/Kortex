/// App module: initializes logging and composes the application.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/clients/clients_context.dart';
import '../modules/session/data/session_provider.dart';
import '../modules/session/domain/session.dart';
import '../modules/tasks/tasks_context.dart';
import '../modules/visits/visits_context.dart';
import 'routes/app_router.dart';
import 'themes/app_theme.dart';

const _logFile = String.fromEnvironment('LOG_FILE');

/// Application controller that owns global UI state (theme mode).
class AppController extends IKortexController {
  /// Current theme mode signal.
  final KortexSignal<ThemeMode> themeMode = KortexSignal<ThemeMode>(
    ThemeMode.light,
  );

  /// Toggles between light and dark theme mode.
  void toggleTheme() {
    themeMode.value = themeMode.value == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  @override
  void onDispose() {
    themeMode.dispose();
    super.onDispose();
  }
}

/// Root application module.
class AppModule implements IKortexAppModule {
  AppModule({required this.router});

  /// Router instance.
  final KortexRouter router;

  @override
  CoreProviders get coreProviders => [
    KortexProvider<KortexRouter>.value(value: router),
    KortexProvider<ISessionProvider>(
      create: (_) => InMemorySessionProvider.demo(),
    ),
    KortexProvider<AppController>(create: (_) => AppController()),
  ];

  @override
  List<IKortexModule> get modules => [
    ClientsModule(),
    VisitsModule(),
    TasksModule(),
  ];

  @override
  Widget buildApp(BuildContext context) {
    final router = context.readKortex<KortexRouter>();
    return KortexWatch(
      builder: (context, _) {
        final app = context.watchKortex<AppController>();
        return MaterialApp.router(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: app.themeMode.value,
          routerConfig: router.goRouter,
        );
      },
    );
  }

  @override
  KortexProvider<T> bind<T extends Object>(
    T Function(IKortexScopeReader scope) create,
  ) {
    return KortexProvider<T>(create: create);
  }

  /// Initializes logging and runs the app.
  static void run() {
    _setupLogging();
    LogManager.scope('App').info('Iniciando POC Kortex');
    runApp(KortexApp(module: AppModule(router: AppRouter.createRouter())));
  }

  /// Builds the root widget for tests with an optional router override.
  @visibleForTesting
  static Widget buildRoot({KortexRouter? router}) {
    final appRouter = router ?? AppRouter.createRouter();
    return KortexApp(module: AppModule(router: appRouter));
  }

  static void _setupLogging() {
    final consoleSink = FormattedLogSink(
      debugPrint,
      formatter: const AnsiTextLogFormatter(),
      threshold: kDebugMode ? LogLevel.debug : LogLevel.info,
    );

    final ILogSink sink = _logFile.isEmpty
        ? consoleSink
        : FunctionLogSink((entry) {
            consoleSink.write(entry);
            FileLogSink(File(_logFile)).write(entry);
          });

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

/// Backward-compatible bootstrap entrypoint.
abstract final class AppBootstrap {
  /// Initializes logging and runs the visits app.
  static void run() => AppModule.run();

  /// Builds the root widget for tests with an optional router override.
  static Widget buildRoot({KortexRouter? router}) =>
      AppModule.buildRoot(router: router);
}
