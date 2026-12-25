import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_state/src/reactive/reactive.dart';
import 'package:kortex_state/src/scope/scope.dart';

class _Repo implements IKortexRepository {
  const _Repo(this.name);

  final String name;
}

class _UseCase implements IKortexUseCases {
  const _UseCase(this.repo);

  final _Repo repo;
}

class _Controller extends IKortexController {
  _Controller(this.useCase);

  final _UseCase useCase;
}

class _TestModule extends IKortexModule {
  _TestModule({
    required this.repo,
    required this.useCase,
    required this.controller,
  });

  final _Repo repo;
  final _UseCase useCase;
  final _Controller controller;

  @override
  List<KortexRepoProvider> get repositories => [
    bindRepo<_Repo>((scope) => repo),
  ];

  @override
  List<KortexUseCaseProvider> get useCases => [
    bindUseCase<_UseCase>((scope) => useCase),
  ];

  @override
  List<KortexControllerProvider> get controllers => [
    bindController<_Controller>((scope) => controller),
  ];
}

class _EmptyModule extends IKortexModule {
  const _EmptyModule();
}

class _BindModule extends IKortexModule {
  _BindModule();

  @override
  List<KortexRepoProvider> get repositories => [
    bindRepo<_Repo>((scope) => const _Repo('bound')),
  ];
}

class _TypedBindModule extends IKortexModule {
  _TypedBindModule();

  @override
  List<KortexRepoProvider> get repositories => [
    bindRepo<_Repo>((scope) => const _Repo('typed-repo')),
  ];

  @override
  List<KortexUseCaseProvider> get useCases => [
    bindUseCase<_UseCase>((scope) => _UseCase(scope.read<_Repo>())),
  ];

  @override
  List<KortexControllerProvider> get controllers => [
    bindController<_Controller>((scope) => _Controller(scope.read<_UseCase>())),
  ];
}

class _FakeReader implements IKortexScopeReader {
  @override
  T read<T>() => throw UnimplementedError();
}

void main() {
  group('IKortexModule', () {
    test('providers compose repositories, use cases, then controllers', () {
      final repo = const _Repo('r');
      final useCase = _UseCase(repo);
      final controller = _Controller(useCase);
      final module = _TestModule(
        repo: repo,
        useCase: useCase,
        controller: controller,
      );

      final List<KortexProvider<dynamic>> providers = module.providers;

      expect(providers, hasLength(3));
      expect(providers[0].createInstance(_FakeReader()), same(repo));
      expect(providers[1].createInstance(_FakeReader()), same(useCase));
      expect(providers[2].createInstance(_FakeReader()), same(controller));
      expect(providers[0].type, _Repo);
      expect(providers[1].type, _UseCase);
      expect(providers[2].type, _Controller);
    });

    test('providers getter comes from extension (not overridden on class)', () {
      final module = _EmptyModule();

      final List<KortexProvider<dynamic>> providers = KortexModuleProviders(
        module,
      ).providers;

      expect(providers, isEmpty);
      // A concrete module that only declares layers still resolves providers via extension.
      final layered = _TestModule(
        repo: const _Repo('r'),
        useCase: const _UseCase(_Repo('r')),
        controller: _Controller(const _UseCase(_Repo('r'))),
      );
      final List<KortexProvider<dynamic>> layeredProviders =
          KortexModuleProviders(layered).providers;
      expect(layeredProviders, hasLength(3));
      expect(layeredProviders[0], isA<KortexProvider<dynamic>>());
    });

    test('bindRepo() exposes a typed repository provider wrapper', () {
      final module = _BindModule();

      final KortexRepoProvider repoProvider = module.repositories.single;
      final KortexProvider<dynamic> provider = repoProvider.raw;

      expect(provider, isA<KortexProvider<_Repo>>());
      expect(provider.type, _Repo);
      expect(provider.isLazy, isFalse);
      expect(provider.isValue, isFalse);
    });

    test(
      'bindRepo/bindUseCase/bindController create typed providers in order',
      () {
        final module = _TypedBindModule();

        final List<KortexProvider<dynamic>> providers = module.providers;

        expect(providers, hasLength(3));
        expect(providers[0], isA<KortexProvider<_Repo>>());
        expect(providers[0].type, _Repo);
        expect(providers[1], isA<KortexProvider<_UseCase>>());
        expect(providers[1].type, _UseCase);
        expect(providers[2], isA<KortexProvider<_Controller>>());
        expect(providers[2].type, _Controller);
      },
    );

    test('layer getters return typed wrappers', () {
      final module = _TypedBindModule();

      expect(module.repositories, isA<List<KortexRepoProvider>>());
      expect(module.useCases, isA<List<KortexUseCaseProvider>>());
      expect(module.controllers, isA<List<KortexControllerProvider>>());

      final repoProvider = module.repositories.single;
      final useCaseProvider = module.useCases.single;
      final controllerProvider = module.controllers.single;
      expect(repoProvider.raw, isA<KortexProvider<_Repo>>());
      expect(useCaseProvider.raw, isA<KortexProvider<_UseCase>>());
      expect(controllerProvider.raw, isA<KortexProvider<_Controller>>());
    });
  });

  group('KortexModuleScope', () {
    testWidgets('mounts a KortexScope with module providers', (tester) async {
      final repo = const _Repo('repo');
      final useCase = _UseCase(repo);
      final controller = _Controller(useCase);
      final module = _TestModule(
        repo: repo,
        useCase: useCase,
        controller: controller,
      );

      _Repo? seenRepo;
      _UseCase? seenUseCase;
      _Controller? seenController;

      await tester.pumpWidget(
        KortexModuleScope(
          module: module,
          child: Builder(
            builder: (context) {
              seenRepo = context.readKortex<_Repo>();
              seenUseCase = context.readKortex<_UseCase>();
              seenController = context.readKortex<_Controller>();
              return const SizedBox();
            },
          ),
        ),
      );

      expect(seenRepo, same(repo));
      expect(seenUseCase, same(useCase));
      expect(seenController, same(controller));
    });

    testWidgets('resolves typed bind helpers through scope', (tester) async {
      final module = _TypedBindModule();

      _Repo? seenRepo;
      _UseCase? seenUseCase;
      _Controller? seenController;

      await tester.pumpWidget(
        KortexModuleScope(
          module: module,
          child: Builder(
            builder: (context) {
              seenRepo = context.readKortex<_Repo>();
              seenUseCase = context.readKortex<_UseCase>();
              seenController = context.readKortex<_Controller>();
              return const SizedBox();
            },
          ),
        ),
      );

      expect(seenRepo?.name, 'typed-repo');
      expect(seenUseCase?.repo, same(seenRepo));
      expect(seenController?.useCase, same(seenUseCase));
    });
  });

  group('IKortexAppModule / KortexApp / runKortexApp', () {
    test('app module bind<T>() creates a typed provider', () {
      final module = _AppModule(label: 'x');
      final provider = module.bind<String>((scope) => scope.read<String>());

      expect(provider, isA<KortexProvider<String>>());
      expect(provider.type, String);
    });

    testWidgets(
      'KortexApp mounts coreProviders and module providers then builds app',
      (tester) async {
        final module = _AppModule(label: 'hello');

        String? core;
        _Repo? repo;

        await tester.pumpWidget(
          KortexApp(
            module: _InlineAppModule(
              coreProviders: [
                KortexProvider<String>.value(value: 'core-value'),
              ],
              modules: [
                _TestModule(
                  repo: const _Repo('r1'),
                  useCase: const _UseCase(_Repo('r1')),
                  controller: _Controller(const _UseCase(_Repo('r1'))),
                ),
              ],
              build: (context) {
                core = context.readKortex<String>();
                repo = context.readKortex<_Repo>();
                return const MaterialApp(
                  home: Text('ok', textDirection: TextDirection.ltr),
                );
              },
            ),
          ),
        );

        expect(core, 'core-value');
        expect(repo?.name, 'r1');
        expect(find.text('ok'), findsOneWidget);
        expect(module.modules, hasLength(1)); // sanity: module is valid
      },
    );

    testWidgets('runKortexApp mounts the composed app', (tester) async {
      final module = _InlineAppModule(
        coreProviders: [KortexProvider<int>.value(value: 7)],
        modules: const [],
        build: (context) {
          final value = context.readKortex<int>();
          return MaterialApp(
            home: Text('value:$value', textDirection: TextDirection.ltr),
          );
        },
      );

      runKortexApp(module);
      await tester.pump();

      expect(find.text('value:7'), findsOneWidget);
    });
  });
}

class _InlineAppModule extends IKortexAppModule {
  _InlineAppModule({
    required this.coreProviders,
    required this.modules,
    required this.build,
  });

  @override
  final List<KortexProvider<dynamic>> coreProviders;

  @override
  final List<IKortexModule> modules;

  final Widget Function(BuildContext context) build;

  @override
  Widget buildApp(BuildContext context) => build(context);
}

class _AppModule extends IKortexAppModule {
  _AppModule({required this.label});

  final String label;

  @override
  List<KortexProvider<dynamic>> get coreProviders => [
    KortexProvider<String>.value(value: 'core'),
  ];

  @override
  List<IKortexModule> get modules => [
    _TestModule(
      repo: const _Repo('repo'),
      useCase: const _UseCase(_Repo('repo')),
      controller: _Controller(const _UseCase(_Repo('repo'))),
    ),
  ];

  @override
  Widget buildApp(BuildContext context) {
    return MaterialApp(home: Text(label, textDirection: TextDirection.ltr));
  }
}
