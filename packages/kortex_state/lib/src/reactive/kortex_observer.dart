/// Observation graph and reactive transaction (`KortexTracker`, batch).
///
/// SRP: track which observer reads which node and consolidate notifications
/// into a batch with a deduplicated queue. It does NOT store values, derive
/// computeds or run effects (those are the nodes' and observers' jobs).
///
/// Patterns: Observer (explicit subscription) + Unit of Work (batch flushed
/// at the outermost exit, including under exceptions).
/// Dependencies: `dart:core` only (pure — no Flutter, no `BuildContext`).
library;

import 'kortex_disposable.dart';

/// Receives the notification that a node was read or changed.
///
/// Called during dependency collection (inside `KortexTracker.runWithObserver`)
/// and for dispatched changes when the observer does not implement
/// [IKortexInvalidationObserver].
abstract interface class IKortexObserver {
  /// Reacts to the read or change of [node].
  void onRead(IKortexReactiveNode node);
}

/// Observer with a distinct callback for dependency invalidation.
///
/// Tracking reads still call [IKortexObserver.onRead]; dispatched changes call
/// [onInvalidate] so an observer can distinguish collection from notification.
abstract interface class IKortexInvalidationObserver
    implements IKortexObserver {
  /// Reacts to the invalidation of [node].
  void onInvalidate(IKortexReactiveNode node);
}

/// Observable source that manages subscribers and disposal.
abstract interface class IKortexReactiveNode implements IKortexDisposable {
  /// Subscribes [observer] (idempotent).
  void addObserver(IKortexObserver observer);

  /// Unsubscribes [observer] (no effect when absent).
  void removeObserver(IKortexObserver observer);

  /// Releases subscribers. A later read through the tracker does not resubscribe.
  @override
  void dispose();
}

/// Tracking frame: active observer plus an optional node collector.
class _TrackingFrame {
  _TrackingFrame(this.observer, this.onTrack);

  final IKortexObserver observer;
  final void Function(IKortexReactiveNode)? onTrack;
}

/// Deduplicated queue of pending notifications (one notice per observer).
class _PendingFlush {
  final Map<IKortexObserver, IKortexReactiveNode> _entries =
      Map<IKortexObserver, IKortexReactiveNode>.identity();

  /// Enqueues [observer] notified by [node] (the first node wins).
  void add(IKortexReactiveNode node, IKortexObserver observer) {
    _entries.putIfAbsent(observer, () => node);
  }

  /// Dispatches everything and empties the queue.
  void flush() {
    if (_entries.isEmpty) return;
    final snapshot = Map<IKortexObserver, IKortexReactiveNode>.identity()
      ..addAll(_entries);
    _entries.clear();
    KortexTracker._dispatchEntries(
      snapshot.entries.map((entry) => _Notification(entry.value, [entry.key])),
    );
  }
}

class _ScheduledEffect {
  const _ScheduledEffect(this.node, this.run);

  final IKortexReactiveNode node;
  final void Function() run;
}

class _Notification {
  const _Notification(this.node, this.observers);

  final IKortexReactiveNode node;
  final List<IKortexObserver> observers;
}

/// One observer failure captured while delivering a reactive notification.
class KortexObserverFailure {
  /// Captures the observer, source node, error and original stack trace.
  const KortexObserverFailure({
    required this.observer,
    required this.node,
    required this.error,
    required this.stackTrace,
  });

  /// Observer that threw.
  final IKortexObserver observer;

  /// Node whose notification was being delivered.
  final IKortexReactiveNode node;

  /// Original thrown object.
  final Object error;

  /// Stack trace at the point where the observer threw.
  final StackTrace stackTrace;
}

/// Observer failures, a cycle cap, or a root effect failure from one dispatch.
class KortexObserverDispatchError extends StateError {
  /// Creates an aggregate while preserving each error and stack trace.
  KortexObserverDispatchError({
    required this.failures,
    this.cycleError,
    this.cycleStackTrace,
    this.rootError,
    this.rootStackTrace,
  }) : super(_dispatchErrorMessage(failures, cycleError, rootError));

  /// All observer failures from the complete dispatch cascade.
  final List<KortexObserverFailure> failures;

  /// Cycle-limit failure, when the cascade exceeded its synchronous limit.
  final Object? cycleError;

  /// Stack trace for [cycleError].
  final StackTrace? cycleStackTrace;

  /// Failure raised by an effect that started a dispatch cycle.
  final Object? rootError;

  /// Stack trace for [rootError].
  final StackTrace? rootStackTrace;

  @override
  String toString() =>
      'KortexObserverDispatchError: ${failures.length} observer failure(s): '
      '$message'
      '${cycleError == null ? '' : '; reentrant notification limit exceeded'}'
      '${rootError == null ? '' : '; root effect failed: $rootError'}';
}

String _dispatchErrorMessage(
  List<KortexObserverFailure> failures,
  Object? cycleError,
  Object? rootError,
) {
  if (cycleError != null) return cycleError.toString();
  if (rootError != null) {
    return rootError is StateError ? rootError.message : rootError.toString();
  }
  final firstError = failures.first.error;
  return firstError is StateError ? firstError.message : firstError.toString();
}

/// Internal coordinator of reactive tracking (not exported by the barrel).
///
/// A stack of frames (`runWithObserver`/`recordRead`), a batch depth counter
/// (`batch`) and tracking suspension (`untracked`).
class KortexTracker {
  KortexTracker._();

  /// Maximum reentrant notifications enqueued in one synchronous cascade.
  static const maxSynchronousNotificationIterations = 100;

  static final List<_TrackingFrame> _frames = [];
  static final _PendingFlush _pending = _PendingFlush();
  static final List<_Notification> _dispatchQueue = [];
  static final Map<IKortexObserver, _ScheduledEffect> _scheduledEffects =
      Map<IKortexObserver, _ScheduledEffect>.identity();
  static var _batchDepth = 0;
  static var _isDispatching = false;
  static var _reentrantNotificationCount = 0;
  static var _initialNotificationsRemaining = 0;

  /// Runs [action] collecting reads into [observer].
  static T runWithObserver<T>(
    IKortexObserver observer,
    T Function() action, {
    void Function(IKortexReactiveNode)? onTrack,
  }) {
    _frames.add(_TrackingFrame(observer, onTrack));
    try {
      return action();
    } finally {
      _frames.removeLast();
    }
  }

  /// Records the read of [node] by the observer on top of the stack.
  ///
  /// With no active frame it does nothing (untracked read).
  static void recordRead(IKortexReactiveNode node) {
    if (_frames.isEmpty) return;
    _trackInTopFrame(node);
  }

  /// Schedules [observers] of [node]: immediately outside a batch, queued inside.
  static void notifyChange(
    IKortexReactiveNode node,
    Set<IKortexObserver> observers,
  ) {
    if (_batchDepth > 0) {
      _stageAll(node, observers);
      return;
    }
    _dispatchNow(node, observers);
  }

  /// Queues an effect once per identity until all pending invalidations drain.
  static void scheduleEffect(
    IKortexObserver observer,
    IKortexReactiveNode node,
    void Function() run,
  ) {
    _scheduledEffects.putIfAbsent(observer, () => _ScheduledEffect(node, run));
    if (!_isDispatching) _dispatchEntries(const []);
  }

  /// Runs an effect inside the same notification cycle as any writes it makes.
  static void runEffect(void Function() run) {
    if (_isDispatching) {
      run();
      return;
    }
    _processQueues(rootAction: run);
  }

  /// Groups mutations: observers are notified once when the outermost batch ends.
  ///
  /// On exception the queue is flushed anyway (the state already changed).
  static void batch(void Function() action) {
    _batchDepth++;
    try {
      action();
    } finally {
      _batchDepth--;
      _flushIfOutermost();
    }
  }

  /// Runs [action] without recording reads (suspends the stack).
  static T untracked<T>(T Function() action) {
    if (_frames.isEmpty) return action();
    return _runDetached(action);
  }

  static void _trackInTopFrame(IKortexReactiveNode node) {
    final frame = _frames.last;
    final observer = frame.observer;
    node.addObserver(observer);
    observer.onRead(node);
    _notifyTrack(frame, node);
  }

  static void _notifyTrack(_TrackingFrame frame, IKortexReactiveNode node) {
    final onTrack = frame.onTrack;
    if (onTrack == null) return;
    onTrack(node);
  }

  static void _stageAll(
    IKortexReactiveNode node,
    Set<IKortexObserver> observers,
  ) {
    for (final observer in observers) {
      _pending.add(node, observer);
    }
  }

  static void _dispatchNow(
    IKortexReactiveNode node,
    Set<IKortexObserver> observers,
  ) {
    _dispatchEntries([_Notification(node, List.of(observers))]);
  }

  static void _dispatchEntries(Iterable<_Notification> notifications) {
    final entries = notifications.toList();
    _dispatchQueue.addAll(entries);
    if (_isDispatching) {
      _reentrantNotificationCount += entries.length;
      return;
    }
    if (_dispatchQueue.isEmpty && _scheduledEffects.isEmpty) return;

    _processQueues();
  }

  static void _processQueues({void Function()? rootAction}) {
    _isDispatching = true;
    _reentrantNotificationCount = 0;
    _initialNotificationsRemaining = _dispatchQueue.length;
    final failures = <KortexObserverFailure>[];
    Object? cycleError;
    StackTrace? cycleStackTrace;
    Object? rootError;
    StackTrace? rootStackTrace;
    try {
      if (rootAction != null) {
        try {
          rootAction();
        } catch (error, stackTrace) {
          rootError = error;
          rootStackTrace = stackTrace;
        }
      }
      cycleError = _drainQueues(failures);
      if (cycleError != null) cycleStackTrace = StackTrace.current;
    } finally {
      _isDispatching = false;
      _dispatchQueue.clear();
      _scheduledEffects.clear();
      _reentrantNotificationCount = 0;
      _initialNotificationsRemaining = 0;
    }

    _throwDispatchFailures(
      failures,
      cycleError,
      cycleStackTrace,
      rootError,
      rootStackTrace,
    );
  }

  static Object? _drainQueues(List<KortexObserverFailure> failures) {
    while (_dispatchQueue.isNotEmpty || _scheduledEffects.isNotEmpty) {
      if (_dispatchQueue.isNotEmpty) {
        if (_initialNotificationsRemaining == 0 &&
            _reentrantNotificationCount >
                maxSynchronousNotificationIterations) {
          final cycleError = StateError(
            'KortexTracker reentrant notification limit exceeded '
            '($maxSynchronousNotificationIterations)',
          );
          _dispatchQueue.clear();
          _scheduledEffects.clear();
          return cycleError;
        }

        final notification = _dispatchQueue.removeAt(0);
        if (_initialNotificationsRemaining > 0) {
          _initialNotificationsRemaining--;
        }
        for (final observer in notification.observers) {
          try {
            if (observer case final IKortexInvalidationObserver invalidation) {
              invalidation.onInvalidate(notification.node);
            } else {
              observer.onRead(notification.node);
            }
          } catch (error, stackTrace) {
            failures.add(
              KortexObserverFailure(
                observer: observer,
                node: notification.node,
                error: error,
                stackTrace: stackTrace,
              ),
            );
          }
        }
        continue;
      }

      final observer = _scheduledEffects.keys.first;
      final scheduled = _scheduledEffects.remove(observer)!;
      try {
        scheduled.run();
      } catch (error, stackTrace) {
        failures.add(
          KortexObserverFailure(
            observer: observer,
            node: scheduled.node,
            error: error,
            stackTrace: stackTrace,
          ),
        );
      }
    }
    return null;
  }

  static void _throwDispatchFailures(
    List<KortexObserverFailure> failures,
    Object? cycleError,
    StackTrace? cycleStackTrace,
    Object? rootError,
    StackTrace? rootStackTrace,
  ) {
    if (failures.isEmpty && cycleError == null && rootError == null) return;
    if (failures.length == 1 && cycleError == null && rootError == null) {
      final failure = failures.single;
      Error.throwWithStackTrace(failure.error, failure.stackTrace);
    }
    if (cycleError != null && failures.isEmpty && rootError == null) {
      Error.throwWithStackTrace(cycleError, cycleStackTrace!);
    }
    if (rootError != null && failures.isEmpty && cycleError == null) {
      Error.throwWithStackTrace(rootError, rootStackTrace!);
    }
    throw KortexObserverDispatchError(
      failures: List.unmodifiable(failures),
      cycleError: cycleError,
      cycleStackTrace: cycleStackTrace,
      rootError: rootError,
      rootStackTrace: rootStackTrace,
    );
  }

  static void _flushIfOutermost() {
    if (_batchDepth > 0) return;
    _pending.flush();
  }

  static T _runDetached<T>(T Function() action) {
    final suspended = List.of(_frames);
    _frames.clear();
    try {
      return action();
    } finally {
      _frames.addAll(suspended);
    }
  }
}

/// Groups signal mutations without glitches (see [KortexTracker.batch]).
void kortexBatch(void Function() action) => KortexTracker.batch(action);

/// Reads signals without registering a dependency (see [KortexTracker.untracked]).
T kortexUntracked<T>(T Function() action) => KortexTracker.untracked(action);
