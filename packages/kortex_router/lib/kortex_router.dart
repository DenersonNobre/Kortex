/// Public API of the `kortex_router` package.
///
/// SRP: re-export the minimal adapter surface over `go_router` with
/// per-entry `KortexScope`, pure guards, and opt-in telemetry.
///
/// Usage: `import 'package:kortex_router/kortex_router.dart';`
library;

export 'src/kortex_extensions.dart';
export 'src/kortex_route.dart';
export 'src/kortex_route_context.dart';
export 'src/kortex_routed_module.dart';
export 'src/kortex_router.dart';
export 'src/kortex_shell_route.dart';
export 'src/kortex_trace_event.dart';
