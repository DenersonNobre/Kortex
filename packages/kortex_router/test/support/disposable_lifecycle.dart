/// Lifecycle gate for `IKortexDisposable` probes created in router tests.
///
/// SRP: register disposables created via [track] and fail the test leaving
/// any of them alive. It does NOT track framework objects (that is
/// `LeakTesting`'s job, enabled in `test/flutter_test_config.dart`).
///
/// Rationale: test probes implement `IKortexDisposable` without extending
/// `ChangeNotifier`, so the Flutter leak tracker cannot see them; without
/// this gate a forgotten scope disposal would stay green.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_router/kortex_router.dart';

/// Contract for test probes whose disposal the gate can observe.
abstract interface class IProbeDisposable implements IKortexDisposable {
  /// Whether [dispose] has run.
  bool get isDisposed;
}

final List<IKortexDisposable> _registry = [];

/// Registers [disposable] for the end-of-test disposal check.
T track<T extends IKortexDisposable>(T disposable) {
  _registry.add(disposable);
  return disposable;
}

/// Clears the registry (start of each test).
void resetTrackedDisposables() => _registry.clear();

/// Fails when any registered disposable is still alive.
void expectAllTrackedDisposed() {
  final alive = [
    for (final disposable in _registry)
      if (!_isDisposed(disposable)) disposable,
  ];
  _registry.clear();
  expect(
    alive,
    isEmpty,
    reason:
        'Disposables not disposed: '
        '${alive.map((item) => item.runtimeType).toList()}',
  );
}

bool _isDisposed(IKortexDisposable disposable) {
  final current = disposable;
  if (current is IProbeDisposable) {
    return current.isDisposed;
  }
  if (current is KortexRouter) {
    return current.isDisposed;
  }
  if (current is IKortexReadonlySignal) {
    return current.isDisposed;
  }
  if (current is KortexDisposeBag) {
    return current.isDisposed;
  }
  return false;
}
