/// Lazy derived value with cache (`KortexComputed`).
///
/// SRP: derive a value from other nodes, recomputing only when read after a
/// change (lazy + cache) and pushing invalidation downstream without eagerly
/// recomputing. It does NOT run side effects (that is `KortexEffect`) nor batch
/// notifications.
///
/// Patterns: Lazy Evaluation + Cache with push-pull invalidation.
/// Dependencies: `dart:core` + the reactive layer (pure).
library;

import 'kortex_observer.dart';
import 'kortex_signal.dart';

/// Preserves a compute failure when notifying its dependents also fails.
class KortexComputedNotificationError implements Exception {
  /// Captures the original compute error and the subsequent notification error.
  const KortexComputedNotificationError({
    required this.computeError,
    required this.computeStackTrace,
    required this.notificationError,
    required this.notificationStackTrace,
  });

  /// Error thrown by the computation.
  final Object computeError;

  /// Original stack trace from the computation.
  final StackTrace computeStackTrace;

  /// Error raised while notifying dependents about the failed computation.
  final Object notificationError;

  /// Original stack trace from notification.
  final StackTrace notificationStackTrace;

  @override
  String toString() =>
      'KortexComputedNotificationError: compute failed: $computeError; '
      'dependent notification failed: $notificationError';
}

/// Value computed from [compute], with cache and lazy invalidation.
///
/// If [compute] throws, its error propagates, partial dependencies are removed
/// and dependents become dirty. The next read retries the computation.
class KortexComputed<T>
    implements IKortexReadonlySignal<T>, IKortexInvalidationObserver {
  /// Creates the derived value with [compute] and an optional [equals]
  /// (defaults to `==`).
  KortexComputed(T Function() compute, {KortexEquals<T>? equals})
    : _compute = compute,
      _equals = equals ?? _plainEquals;

  static const _disposedMessage = 'KortexComputed used after dispose()';
  static const _cycleMessage =
      'Circular dependency detected while evaluating KortexComputed';

  final T Function() _compute;
  final KortexEquals<T> _equals;
  final Set<IKortexObserver> _observers = {};
  final Set<IKortexReactiveNode> _deps = {};
  T? _cached;
  var _hasValue = false;
  var _isDirty = true;
  var _isCollecting = false;
  var _isComputing = false;
  var _isDisposed = false;

  @override
  bool get isDisposed => _isDisposed;

  @override
  T get value {
    _requireAlive();
    _ensureFresh();
    KortexTracker.recordRead(this);
    return _cached as T;
  }

  @override
  T peek() {
    _requireAlive();
    _ensureFresh();
    return _cached as T;
  }

  @override
  void onRead(IKortexReactiveNode node) {
    if (_isDisposed) return;
    if (_isCollecting) {
      _deps.add(node);
      return;
    }
    _invalidate();
  }

  @override
  void onInvalidate(IKortexReactiveNode node) {
    if (_isDisposed) return;
    _invalidate();
  }

  @override
  void addObserver(IKortexObserver observer) {
    _observers.add(observer);
  }

  @override
  void removeObserver(IKortexObserver observer) {
    _observers.remove(observer);
    if (_observers.isEmpty && !_isDisposed) {
      _isDirty = true;
      _unsubscribeAll();
    }
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _unsubscribeAll();
    _observers.clear();
  }

  void _ensureFresh() {
    if (!_isDirty && _hasValue) return;
    _recompute();
  }

  void _recompute() {
    if (_isComputing) throw StateError(_cycleMessage);
    _isComputing = true;
    late final T next;
    try {
      _unsubscribeAll();
      next = _collect();
    } catch (error, stackTrace) {
      _isDirty = true;
      _unsubscribeAll();
      // Let dependent retries run after this computation leaves its guard.
      _isComputing = false;
      try {
        KortexTracker.notifyChange(this, _observers);
      } catch (notificationError, notificationStackTrace) {
        throw KortexComputedNotificationError(
          computeError: error,
          computeStackTrace: stackTrace,
          notificationError: notificationError,
          notificationStackTrace: notificationStackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    } finally {
      _isComputing = false;
    }
    _isDirty = false;
    if (!_hasValue) {
      _storeFirst(next);
      return;
    }
    _storeIfChanged(next);
  }

  T _collect() {
    _isCollecting = true;
    try {
      return KortexTracker.runWithObserver(this, _compute);
    } finally {
      _isCollecting = false;
    }
  }

  void _storeFirst(T next) {
    _cached = next;
    _hasValue = true;
  }

  void _storeIfChanged(T next) {
    final previous = _cached as T;
    if (_equals(previous, next)) return;
    _cached = next;
  }

  /// Pushes dirtiness without recomputing; downstream pulls the value on read.
  void _invalidate() {
    _isDirty = true;
    if (_observers.isEmpty) {
      _unsubscribeAll();
      return;
    }
    KortexTracker.notifyChange(this, _observers);
  }

  void _unsubscribeAll() {
    for (final dep in List.of(_deps)) {
      dep.removeObserver(this);
    }
    _deps.clear();
  }

  void _requireAlive() {
    if (_isDisposed) throw StateError(_disposedMessage);
  }
}

bool _plainEquals<T>(T previous, T next) => previous == next;

/// Ergonomic shortcut for `KortexComputed(...)`.
KortexComputed<T> kortexComputed<T>(
  T Function() compute, {
  KortexEquals<T>? equals,
}) => KortexComputed(compute, equals: equals);
