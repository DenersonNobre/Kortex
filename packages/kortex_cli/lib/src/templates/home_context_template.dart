String homeContextTemplate(String appTitle) => r"""
import 'package:go_router/go_router.dart'; // ignore: depend_on_referenced_packages
import 'package:kortex_state/kortex_state.dart';

import '../../app/app_shell.dart';
import 'features/counter/home_controller.dart';

/// Composition root for the home module.
class HomeModule extends IKortexRoutedModule {
  @override
  ControllerProviders get controllers => [
        bindController<HomeController>((_) => HomeController()),
      ];

  @override
  List<RouteBase> get routes => [
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) => const AppShell(),
        ),
      ];
}

/// Backward-compatible context name.
typedef HomeContext = HomeModule;
""";
