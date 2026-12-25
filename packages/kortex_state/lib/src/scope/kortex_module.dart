/// Module contract for composing Kortex scopes by feature (`IKortexModule`).
///
/// SRP: declare repository, use-case, and controller providers for a feature
/// module and expose a deterministic composition order. It does NOT own
/// instances, perform navigation, or hold global state.
///
/// Pattern: explicit module composition + Flutter scope mounting.
/// Dependencies: `package:flutter/widgets.dart` + scope/controller types.
library;

import 'package:flutter/widgets.dart';

import '../reactive/kortex_controller.dart';
import 'kortex_provider.dart';
import 'kortex_scope.dart';

/// Marker contract for repository-layer dependencies.
abstract interface class IKortexRepository {}

/// Marker contract for use-case-layer dependencies.
abstract interface class IKortexUseCases {}

/// Opaque wrapper for a repository provider declaration.
extension type const KortexRepoProvider._(KortexProvider<dynamic> raw) {}

/// Opaque wrapper for a use-case provider declaration.
extension type const KortexUseCaseProvider._(KortexProvider<dynamic> raw) {}

/// Opaque wrapper for a controller provider declaration.
extension type const KortexControllerProvider._(KortexProvider<dynamic> raw) {}

/// Short alias for repository provider lists.
typedef RepoProviders = List<KortexRepoProvider>;

/// Short alias for use-case provider lists.
typedef UseCaseProviders = List<KortexUseCaseProvider>;

/// Short alias for controller provider lists.
typedef ControllerProviders = List<KortexControllerProvider>;

/// Short alias for core/root provider lists.
typedef CoreProviders = List<KortexProvider<dynamic>>;

/// Feature module declaring Kortex providers by layer.
abstract class IKortexModule {
  /// Creates a module declaration.
  const IKortexModule();

  /// Repository providers for this module.
  RepoProviders get repositories => const [];

  /// Use-case providers for this module.
  UseCaseProviders get useCases => const [];

  /// Controller providers for this module.
  ControllerProviders get controllers => const [];

  /// Creates a typed provider bound to the scope reader.
  KortexProvider<T> bind<T extends Object>(
    T Function(IKortexScopeReader scope) create,
  ) {
    return KortexProvider<T>(create: create);
  }

  /// Creates a typed repository provider for this module.
  KortexRepoProvider bindRepo<T extends IKortexRepository>(
    T Function(IKortexScopeReader scope) create,
  ) => KortexRepoProvider._(KortexProvider<T>(create: create));

  /// Creates a typed use-case provider for this module.
  KortexUseCaseProvider bindUseCase<T extends IKortexUseCases>(
    T Function(IKortexScopeReader scope) create,
  ) => KortexUseCaseProvider._(KortexProvider<T>(create: create));

  /// Creates a typed controller provider for this module.
  KortexControllerProvider bindController<T extends IKortexController>(
    T Function(IKortexScopeReader scope) create,
  ) => KortexControllerProvider._(KortexProvider<T>(create: create));
}

/// Provider composition for [IKortexModule].
extension KortexModuleProviders on IKortexModule {
  /// All module providers in layer order: repositories, use cases, controllers.
  List<KortexProvider<dynamic>> get providers => <KortexProvider<dynamic>>[
    for (final r in repositories) r.raw,
    for (final u in useCases) u.raw,
    for (final c in controllers) c.raw,
  ];
}

/// Mounts a [KortexScope] with providers declared by [module].
class KortexModuleScope extends StatelessWidget {
  /// Creates a scope for [module].
  const KortexModuleScope({
    super.key,
    required this.module,
    required this.child,
  });

  /// Module that declares the providers.
  final IKortexModule module;

  /// Subtree with access to module dependencies.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KortexScope(providers: module.providers, child: child);
  }
}

/// Application root module that composes core providers and feature modules.
abstract class IKortexAppModule {
  /// Core providers registered before feature modules.
  CoreProviders get coreProviders => const [];

  /// Feature modules composed by the application.
  List<IKortexModule> get modules;

  /// Builds the application widget under the composed Kortex scope.
  Widget buildApp(BuildContext context);

  /// Creates a typed provider bound to the scope reader.
  KortexProvider<T> bind<T extends Object>(
    T Function(IKortexScopeReader scope) create,
  ) {
    return KortexProvider<T>(create: create);
  }
}

/// Root widget that mounts [KortexScope] for an [IKortexAppModule].
class KortexApp extends StatelessWidget {
  /// Creates the application root for [module].
  const KortexApp({super.key, required this.module});

  /// Application module declaring providers and root widget.
  final IKortexAppModule module;

  @override
  Widget build(BuildContext context) {
    final providers = <KortexProvider<dynamic>>[
      ...module.coreProviders,
      for (final m in module.modules) ...m.providers,
    ];
    return KortexScope(
      providers: providers,
      child: Builder(builder: module.buildApp),
    );
  }
}

/// Runs a Flutter app composed by [module].
void runKortexApp(IKortexAppModule module) {
  runApp(KortexApp(module: module));
}
