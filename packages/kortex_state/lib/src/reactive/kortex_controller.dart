/// Base controller with an explicit lifecycle (`IKortexController`).
///
/// SRP: provide an integrated `KortexDisposeBag` and an `onDispose()` hook
/// for controllers, without initialization magic (everything happens in the
/// constructor). It does NOT do service location, routing or global state.
///
/// Patterns: Template Method (`dispose` orchestrates `onDispose` + bag).
/// Dependencies: Flutter SDK lifecycle annotation + pure disposable contract.
library;

import 'package:flutter/foundation.dart' show mustCallSuper;

import 'kortex_disposable.dart';

/// Base class for controllers with deterministic disposal.
///
/// Initialization happens exclusively in the constructor (no magic `onInit`),
/// keeping it directly testable outside a `KortexScope`. Subclasses that
/// override [dispose] must call `super.dispose()`.
/// Debug lifecycle logger for `IKortexController` (active only in `assert` mode).
abstract final class KortexDebugLog {
  /// Optional custom sink (e.g. forwarding to `LogManager`).
  static void Function(String message)? onLog;

  /// Enables or disables automatic lifecycle logs in debug mode.
  static bool enabled = true;

  /// Emits [message] when [enabled] is true.
  static void emit(String message) {
    if (!enabled) return;
    if (onLog != null) {
      onLog!(message);
      return;
    }
    // ignore: avoid_print
    print(message);
  }
}

/// Holds failures from both a controller hook and its disposal bag.
class KortexControllerDisposeError implements Exception {
  /// Creates an error for failures from `onDispose` and the dispose bag.
  const KortexControllerDisposeError({
    required this.onDisposeError,
    required this.onDisposeStackTrace,
    required this.disposeBagError,
    required this.disposeBagStackTrace,
  });

  /// Error thrown by the controller's `onDispose` hook.
  final Object onDisposeError;

  /// Stack trace for [onDisposeError].
  final StackTrace onDisposeStackTrace;

  /// Error thrown while disposing the controller's bag.
  final Object disposeBagError;

  /// Stack trace for [disposeBagError].
  final StackTrace disposeBagStackTrace;

  @override
  String toString() =>
      'KortexControllerDisposeError: onDispose failed: $onDisposeError; '
      'disposeBag failed: $disposeBagError';
}

abstract class IKortexController implements IKortexDisposable {
  /// Creates the controller and logs its instantiation in debug mode.
  IKortexController() {
    assert(() {
      KortexDebugLog.emit('[Kortex] $runtimeType created');
      return true;
    }());
  }

  /// Integrated bag; every resource registered here is released on [dispose].
  final KortexDisposeBag disposeBag = KortexDisposeBag();

  /// Whether this controller has already been disposed.
  bool get isDisposed => disposeBag.isDisposed;

  /// Registers [item] in the [disposeBag] and returns it (constructor use).
  T autoDispose<T extends IKortexDisposable>(T item) => disposeBag.add(item);

  /// Optional hook invoked by [dispose], before the [disposeBag].
  void onDispose() {}

  /// Disposes this controller: [onDispose] first, then the [disposeBag].
  ///
  /// Idempotent and protected against re-execution.
  @override
  @mustCallSuper
  void dispose() {
    if (isDisposed) return;
    Object? hookError;
    StackTrace? hookStackTrace;
    Object? bagError;
    StackTrace? bagStackTrace;
    try {
      onDispose();
    } catch (error, stackTrace) {
      hookError = error;
      hookStackTrace = stackTrace;
    } finally {
      try {
        disposeBag.dispose();
      } catch (error, stackTrace) {
        bagError = error;
        bagStackTrace = stackTrace;
      }
    }
    if (hookError != null && bagError != null) {
      throw KortexControllerDisposeError(
        onDisposeError: hookError,
        onDisposeStackTrace: hookStackTrace!,
        disposeBagError: bagError,
        disposeBagStackTrace: bagStackTrace!,
      );
    }
    if (hookError != null) {
      Error.throwWithStackTrace(hookError, hookStackTrace!);
    }
    if (bagError != null) {
      Error.throwWithStackTrace(bagError, bagStackTrace!);
    }
    assert(() {
      KortexDebugLog.emit('[Kortex] $runtimeType disposed');
      return true;
    }());
  }
}
