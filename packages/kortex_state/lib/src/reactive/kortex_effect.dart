/// Automatic reaction to signals in pure Dart (`KortexEffect`).
///
/// SRP: re-run the effect when its dependencies change, with cleanup
/// (`onCleanup`), debouncing and explicit disposal. It does NOT hold an
/// observable value (it is not a node) nor batch notifications.
///
/// Patterns: Observer (leaf) + Debounce via a `dart:async` Timer.
/// Dependencies: `dart:async`, `dart:core` + the reactive layer (pure).
library;

import 'dart:async';

import 'kortex_disposable.dart';
import 'kortex_observer.dart';

/// Cleanup registered through `onCleanup` (runs before the next round).
typedef KortexCleanup = void Function();

/// Registers the cleanup of the effect's current round.
typedef KortexEffectCleanupRegistrar = void Function(KortexCleanup cleanup);

/// Effect body; receives the cleanup registrar.
typedef KortexEffectCallback = void Function(
  KortexEffectCleanupRegistrar onCleanup,
);

/// One dependency-removal failure encountered after an effect body failed.
class KortexEffectCleanupFailure {
  /// Captures the cleanup error and its original stack trace.
  const KortexEffectCleanupFailure(this.error, this.stackTrace);

  /// Error raised while removing a dependency.
  final Object error;

  /// Original stack trace from removing the dependency.
  final StackTrace stackTrace;
}

/// Preserves an effect-body failure when removing its partial dependencies fails.
class KortexEffectExecutionError implements Exception {
  /// Captures the body failure and every failure removing its dependencies.
  KortexEffectExecutionError({
    required this.effectError,
    required this.effectStackTrace,
    required List<KortexEffectCleanupFailure> cleanupFailures,
  }) : cleanupFailures = List.unmodifiable(cleanupFailures);

  /// Error thrown by the effect body.
  final Object effectError;

  /// Original stack trace from the effect body.
  final StackTrace effectStackTrace;

  /// All errors raised while removing dependencies collected by the failed run.
  final List<KortexEffectCleanupFailure> cleanupFailures;

  @override
  String toString() =>
      'KortexEffectExecutionError: effect failed: $effectError; '
      'dependency cleanup also failed: '
      '${cleanupFailures.map((failure) => failure.error).join('; ')}';
}

/// Reactive side effect with `onCleanup`, `debounce` and `dispose`.
///
/// Runs on creation and is rescheduled on every dependency change
/// (immediately or after [debounce]). Synchronous invalidations are queued,
/// allowing self-writing effects to converge without recursive execution.
class KortexEffect implements IKortexInvalidationObserver, IKortexDisposable {
  /// Creates and immediately runs the [effect].
  KortexEffect(this._effect, {this._debounce}) {
    KortexTracker.runEffect(_run);
  }

  final KortexEffectCallback _effect;
  final Duration? _debounce;
  final Set<IKortexReactiveNode> _deps = {};
  Timer? _timer;
  KortexCleanup? _cleanup;
  var _isCollecting = false;
  var _isDisposed = false;

  @override
  void onRead(IKortexReactiveNode node) {
    if (_isDisposed) return;
    if (_isCollecting) {
      _deps.add(node);
      return;
    }
    KortexTracker.scheduleEffect(this, node, _schedule);
  }

  @override
  void onInvalidate(IKortexReactiveNode node) {
    if (_isDisposed) return;
    KortexTracker.scheduleEffect(this, node, _schedule);
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _cancelTimer();
    try {
      _runCleanup();
    } finally {
      _unsubscribeAll();
    }
  }

  void _schedule() {
    if (_isDisposed) return;
    final debounce = _debounce;
    if (debounce == null) {
      _rerun();
      return;
    }
    _cancelTimer();
    _timer = Timer(debounce, () {
      _timer = null;
      KortexTracker.runEffect(_rerun);
    });
  }

  void _rerun() {
    if (_isDisposed) return;
    _runCleanup();
    _run();
  }

  void _run() {
    if (_isDisposed) return;
    _isCollecting = true;
    try {
      _unsubscribeAll();
      KortexTracker.runWithObserver(this, () => _effect(_registerCleanup));
    } catch (error, stackTrace) {
      final cleanupFailures = _unsubscribeAllAfterFailure();
      if (cleanupFailures.isNotEmpty) {
        throw KortexEffectExecutionError(
          effectError: error,
          effectStackTrace: stackTrace,
          cleanupFailures: cleanupFailures,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    } finally {
      _isCollecting = false;
    }
  }

  void _registerCleanup(KortexCleanup cleanup) {
    _cleanup = cleanup;
  }

  void _runCleanup() {
    final cleanup = _cleanup;
    _cleanup = null;
    if (cleanup == null) return;
    cleanup();
  }

  void _cancelTimer() {
    final timer = _timer;
    _timer = null;
    if (timer == null) return;
    timer.cancel();
  }

  void _unsubscribeAll() {
    for (final dep in List.of(_deps)) {
      dep.removeObserver(this);
    }
    _deps.clear();
  }

  List<KortexEffectCleanupFailure> _unsubscribeAllAfterFailure() {
    final failures = <KortexEffectCleanupFailure>[];
    for (final dep in List.of(_deps)) {
      try {
        dep.removeObserver(this);
      } catch (error, stackTrace) {
        failures.add(KortexEffectCleanupFailure(error, stackTrace));
      }
    }
    _deps.clear();
    return failures;
  }
}

/// Ergonomic shortcut for `KortexEffect(...)`.
KortexEffect kortexEffect(KortexEffectCallback effect, {Duration? debounce}) =>
    KortexEffect(effect, debounce: debounce);
