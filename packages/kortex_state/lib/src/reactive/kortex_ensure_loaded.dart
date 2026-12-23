import 'kortex_controller.dart';

/// Guarantees single execution of an asynchronous load per controller instance.
///
/// Replaces the repeated `_loaded` / `if (_loaded) return;` / `_loaded = true`
/// boilerplate with `ensureLoaded() => runOnce(load);`.
mixin KortexEnsureLoaded on IKortexController {
  bool _firstLoadDone = false;

  /// Runs [load] only once; subsequent calls are no-ops.
  Future<void> runOnce(Future<void> Function() load) async {
    if (_firstLoadDone) return;
    _firstLoadDone = true;
    await load();
  }
}
