import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

import 'support/disposable_lifecycle.dart';

/// Enables leak tracking for all tests in `kortex_router`.
///
/// Two layers, mirroring the workspace pattern: `LeakTesting` covers
/// framework-tracked objects (including the underlying `GoRouter`), while
/// `track`/`expectAllTrackedDisposed` covers `IKortexDisposable` probes that
/// the framework tracker cannot see.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  LeakTesting.enable();
  setUp(resetTrackedDisposables);
  tearDown(expectAllTrackedDisposed);
  await testMain();
}
