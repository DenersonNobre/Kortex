import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';
import 'package:kortex_router/kortex_router.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

final class ExampleAuthGuard implements IKortexGuard {
  ExampleAuthGuard(this.status);

  final IKortexReadonlySignal<AuthStatus> status;

  @override
  String? redirect(KortexRouteContext context) {
    return switch (status.peek()) {
      AuthStatus.loading => context.matchedLocation == '/splash'
          ? null
          : '/splash',
      AuthStatus.unauthenticated => context.matchedLocation == '/login'
          ? null
          : '/login',
      AuthStatus.authenticated =>
        (context.matchedLocation == '/login' ||
                context.matchedLocation == '/splash')
            ? '/home'
            : null,
    };
  }
}

class ExampleHomeController implements IKortexDisposable {
  var disposedCount = 0;

  @override
  void dispose() {
    disposedCount++;
  }
}

void main() {
  final status = KortexSignal(AuthStatus.authenticated);
  final router = KortexRouter(
    routes: <KortexRoute>[
      KortexRoute(
        path: '/',
        builder: (context, route) => const ExampleHomePage(),
      ),
      KortexRoute(
        path: '/login',
        builder: (context, route) => const ExampleLoginPage(),
      ),
      KortexRoute(
        path: '/splash',
        builder: (context, route) => const ExampleSplashPage(),
      ),
      KortexRoute(
        path: '/home',
        providers: <KortexProvider<dynamic>>[
          KortexProvider<ExampleHomeController>(
            create: (_) => ExampleHomeController(),
          ),
        ],
        builder: (context, route) => const ExampleScopedHomePage(),
      ),
    ],
    guards: <IKortexGuard>[ExampleAuthGuard(status)],
    refreshSignals: <IKortexReadonlySignal<dynamic>>[status],
  );
  runApp(ExampleApp(router: router));
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key, required this.router});

  final KortexRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(routerConfig: router.goRouter);
  }
}

class ExampleHomePage extends StatelessWidget {
  const ExampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('kortex_router example')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => context.kortexGo('/home'),
              child: const Text('Go home (scoped)'),
            ),
            FilledButton(
              onPressed: () => context.kortexPush<int>('/login'),
              child: const Text('Push login'),
            ),
          ],
        ),
      ),
    );
  }
}

class ExampleScopedHomePage extends StatelessWidget {
  const ExampleScopedHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watchKortex<ExampleHomeController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Scoped home')),
      body: Center(
        child: Text('Controller alive: ${controller.disposedCount == 0}'),
      ),
    );
  }
}

class ExampleLoginPage extends StatelessWidget {
  const ExampleLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.kortexPop<int>(42),
          child: const Text('Close with 42'),
        ),
      ),
    );
  }
}

class ExampleSplashPage extends StatelessWidget {
  const ExampleSplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Loading session')));
  }
}
