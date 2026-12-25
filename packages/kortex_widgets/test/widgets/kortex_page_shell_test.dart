import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_state/kortex_state.dart';
import 'package:kortex_widgets/kortex_widgets.dart';

/// Fake loader with a gate and programmable failures (no real network).
class _FakeSource {
  _FakeSource();

  Completer<String>? gate;
  Object? failure;
  int calls = 0;

  Future<String> load() {
    calls++;
    final gate = this.gate;
    if (gate != null) return gate.future;
    final failure = this.failure;
    if (failure != null) return Future<String>.error(failure);
    return Future<String>.value('hello');
  }
}

/// Resources owned by the running test (house leak gate, `UC-12.00` pattern).
final List<KortexResource<String>> _openResources = [];

KortexResource<String> _track(KortexResource<String> resource) {
  _openResources.add(resource);
  return resource;
}

Widget _wrap(Widget child) => MaterialApp(home: child);

/// Hosts a shell with `useScaffold: false` without adding a `Scaffold`.
Widget _bareHost(Widget child) => MaterialApp(home: Material(child: child));

Widget _shell(
  KortexResource<String> resource, {
  bool useScaffold = true,
  String? title,
  List<Widget> actions = const [],
  Widget? floatingActionButton,
  IKortex<String?>? error,
  ValueListenable<bool>? isBusy,
  ValueChanged<String>? onSearchChanged,
  String searchHint = 'Search...',
  TextEditingController? searchController,
  WidgetBuilder? loadingBuilder,
  KortexErrorWidgetBuilder? errorBuilder,
  VoidCallback? onRetry,
  String retryLabel = 'Retry',
  bool Function(String value)? isEmpty,
  WidgetBuilder? emptyBuilder,
  String emptyTitle = 'No items',
  Widget Function(BuildContext context, String value)? dataBuilder,
}) => KortexPageShell<String>(
  resource: resource,
  dataBuilder:
      dataBuilder ??
      (context, value) => Text(value, key: const ValueKey<String>('data')),
  useScaffold: useScaffold,
  title: title,
  actions: actions,
  floatingActionButton: floatingActionButton,
  error: error,
  isBusy: isBusy,
  onSearchChanged: onSearchChanged,
  searchHint: searchHint,
  searchController: searchController,
  loadingBuilder: loadingBuilder,
  errorBuilder: errorBuilder,
  onRetry: onRetry,
  retryLabel: retryLabel,
  isEmpty: isEmpty,
  emptyBuilder: emptyBuilder,
  emptyTitle: emptyTitle,
);

Future<void> _unmountAndDispose(
  WidgetTester tester,
  KortexResource<String> resource,
) async {
  await tester.pumpWidget(const SizedBox());
  expect(resource.isDisposed, isFalse);
  resource.dispose();
  expect(resource.isDisposed, isTrue);
}

void main() {
  tearDown(() {
    final forgotten = <KortexResource<String>>[];
    final alive = <KortexResource<String>>[];
    for (final resource in _openResources) {
      if (!resource.isDisposed) forgotten.add(resource);
      if (!resource.isDisposed) resource.dispose();
      if (!resource.isDisposed) alive.add(resource);
    }
    _openResources.clear();
    expect(
      forgotten,
      isEmpty,
      reason: 'Resources esquecidos sem dispose: $forgotten',
    );
    expect(alive, isEmpty, reason: 'Resources nao descartados: $alive');
  });

  group('KortexPageShell loading', () {
    testWidgets('shows default Loading while the resource is pending', (
      tester,
    ) async {
      final source = _FakeSource()..gate = Completer<String>();
      final resource = _track(
        KortexResource<String>(source.load, immediate: false),
      );

      await tester.pumpWidget(_wrap(_shell(resource)));
      final pending = resource.refresh();
      await tester.pump();

      expect(find.byType(Loading), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('data')), findsNothing);

      source.gate!.complete('hello');
      await pending;
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('data')), findsOneWidget);

      await _unmountAndDispose(tester, resource);
    });

    testWidgets('loadingBuilder overrides the loading branch', (tester) async {
      final source = _FakeSource()..gate = Completer<String>();
      final resource = _track(
        KortexResource<String>(source.load, immediate: false),
      );

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            loadingBuilder: (context) => const Text('custom loading'),
          ),
        ),
      );
      final pending = resource.refresh();
      await tester.pump();

      expect(find.text('custom loading'), findsOneWidget);
      expect(find.byType(Loading), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      source.gate!.complete('hello');
      await pending;
      await tester.pumpAndSettle();
      expect(find.text('custom loading'), findsNothing);
      expect(find.byKey(const ValueKey<String>('data')), findsOneWidget);

      await _unmountAndDispose(tester, resource);
    });
  });

  group('KortexPageShell data', () {
    testWidgets('renders the resolved value through dataBuilder', (
      tester,
    ) async {
      final source = _FakeSource();
      final resource = _track(
        KortexResource<String>(source.load, immediate: false),
      );

      await tester.pumpWidget(_wrap(_shell(resource)));
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('data')), findsOneWidget);
      expect(find.text('hello'), findsOneWidget);
      expect(find.byType(Loading), findsNothing);
      expect(find.byType(EmptyState), findsNothing);

      await _unmountAndDispose(tester, resource);
    });
  });

  group('KortexPageShell empty', () {
    testWidgets('isEmpty renders EmptyState with the default title', (
      tester,
    ) async {
      var dataBuilt = false;
      final resource = _track(
        KortexResource<String>(() async => '', immediate: false),
      );

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            isEmpty: (value) => value.isEmpty,
            dataBuilder: (context, value) {
              dataBuilt = true;
              return Text('data:$value');
            },
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No items'), findsOneWidget);
      expect(dataBuilt, isFalse);
      expect(find.text('data:'), findsNothing);

      await _unmountAndDispose(tester, resource);
    });

    testWidgets('emptyTitle overrides the empty title', (tester) async {
      final resource = _track(
        KortexResource<String>(() async => '', immediate: false),
      );

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            isEmpty: (value) => value.isEmpty,
            emptyTitle: 'Nothing here',
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('No items'), findsNothing);

      await _unmountAndDispose(tester, resource);
    });

    testWidgets('emptyBuilder overrides the empty branch', (tester) async {
      final resource = _track(
        KortexResource<String>(() async => '', immediate: false),
      );

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            isEmpty: (value) => value.isEmpty,
            emptyBuilder: (context) => const Text('custom empty'),
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.text('custom empty'), findsOneWidget);
      expect(find.byType(EmptyState), findsNothing);
      expect(find.text('No items'), findsNothing);

      await _unmountAndDispose(tester, resource);
    });

    testWidgets(
      'non-empty value renders dataBuilder even when isEmpty exists',
      (tester) async {
        final resource = _track(
          KortexResource<String>(() async => 'value', immediate: false),
        );

        await tester.pumpWidget(
          _wrap(_shell(resource, isEmpty: (value) => value.isEmpty)),
        );
        await resource.refresh();
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey<String>('data')), findsOneWidget);
        expect(find.text('value'), findsOneWidget);
        expect(find.byType(EmptyState), findsNothing);

        await _unmountAndDispose(tester, resource);
      },
    );
  });

  group('KortexPageShell error + retry', () {
    testWidgets(
      'shows ErrorRetryView and default retry calls resource.refresh',
      (tester) async {
        final source = _FakeSource()..failure = 'page boom';
        final resource = _track(
          KortexResource<String>(source.load, immediate: false),
        );

        await tester.pumpWidget(_wrap(_shell(resource)));
        await resource.refresh();
        await tester.pumpAndSettle();

        expect(find.byType(ErrorRetryView), findsOneWidget);
        expect(find.text('page boom'), findsOneWidget);
        expect(find.byTooltip('Retry'), findsOneWidget);
        expect(find.byKey(const ValueKey<String>('data')), findsNothing);

        source.failure = null;
        await tester.tap(find.byTooltip('Retry'));
        await tester.pumpAndSettle();

        expect(find.text('hello'), findsOneWidget);
        expect(find.byType(ErrorRetryView), findsNothing);
        expect(source.calls, 2);

        await _unmountAndDispose(tester, resource);
      },
    );

    testWidgets('custom onRetry is used instead of resource.refresh', (
      tester,
    ) async {
      final source = _FakeSource()..failure = 'page boom';
      final resource = _track(
        KortexResource<String>(source.load, immediate: false),
      );
      var customRetries = 0;

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            onRetry: () => customRetries++,
            retryLabel: 'Try again',
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.byTooltip('Try again'), findsOneWidget);
      expect(source.calls, 1);

      await tester.tap(find.byTooltip('Try again'));
      await tester.pump();

      expect(customRetries, 1);
      expect(source.calls, 1);
      expect(find.text('page boom'), findsOneWidget);

      await _unmountAndDispose(tester, resource);
    });

    testWidgets('errorBuilder overrides the error branch', (tester) async {
      final source = _FakeSource()..failure = 'page boom';
      final resource = _track(
        KortexResource<String>(source.load, immediate: false),
      );
      StackTrace? seenStack;

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            errorBuilder: (context, error, stackTrace) {
              seenStack = stackTrace;
              return Text('custom error: $error');
            },
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.text('custom error: page boom'), findsOneWidget);
      expect(find.byType(ErrorRetryView), findsNothing);
      expect(seenStack, isNotNull);

      await _unmountAndDispose(tester, resource);
    });
  });

  group('KortexPageShell SnackBar via error signal', () {
    testWidgets('emits non-empty message as SnackBar and ignores empty', (
      tester,
    ) async {
      final signal = KortexSignal<String>('');
      addTearDown(signal.dispose);
      final resource = _track(
        KortexResource<String>(() async => 'hello', immediate: false),
      );

      await tester.pumpWidget(_wrap(_shell(resource, error: signal)));
      await resource.refresh();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      signal.value = 'Something failed';
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Something failed'), findsOneWidget);

      // Let the SnackBar auto-dismiss before testing the empty emission.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      signal.value = '';
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(find.text(''), findsNothing);

      await _unmountAndDispose(tester, resource);
    });

    testWidgets('accepts a nullable KortexSignal<String?> via covariance', (
      tester,
    ) async {
      final signal = KortexSignal<String?>(null);
      addTearDown(signal.dispose);
      final resource = _track(
        KortexResource<String>(() async => 'hello', immediate: false),
      );

      await tester.pumpWidget(_wrap(_shell(resource, error: signal)));
      await resource.refresh();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      signal.value = null;
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      signal.value = 'Nullable alert';
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Nullable alert'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      signal.value = null;
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      await _unmountAndDispose(tester, resource);
    });
  });

  group('KortexPageShell isBusy', () {
    testWidgets('BusyOverlay blocks while busy and unblocks when false', (
      tester,
    ) async {
      final busy = ValueNotifier<bool>(true);
      addTearDown(busy.dispose);
      final resource = _track(
        KortexResource<String>(() async => 'hello', immediate: false),
      );

      await tester.pumpWidget(_wrap(_shell(resource, isBusy: busy)));
      await resource.refresh();
      await tester.pump();

      expect(find.byType(BusyOverlay), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('hello'), findsOneWidget);
      final busyBarrierCount = find.byType(ModalBarrier).evaluate().length;

      busy.value = false;
      await tester.pump();

      expect(find.byType(BusyOverlay), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('hello'), findsOneWidget);
      final idleBarrierCount = find.byType(ModalBarrier).evaluate().length;
      expect(busyBarrierCount, idleBarrierCount + 1);

      busy.value = true;
      await tester.pump();
      expect(find.byType(ModalBarrier).evaluate().length, idleBarrierCount + 1);

      await _unmountAndDispose(tester, resource);
    });
  });

  group('KortexPageShell search', () {
    testWidgets('renders SearchPanel and forwards typed text', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final queries = <String>[];
      final resource = _track(
        KortexResource<String>(() async => 'hello', immediate: false),
      );

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            onSearchChanged: queries.add,
            searchHint: 'Find items',
            searchController: controller,
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.byType(SearchPanel), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).decoration?.hintText,
        'Find items',
      );
      expect(find.text('hello'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();

      expect(queries, ['abc']);
      expect(controller.text, 'abc');
      expect(find.byKey(const ValueKey<String>('data')), findsOneWidget);

      await _unmountAndDispose(tester, resource);
    });

    testWidgets('omits search when onSearchChanged is null', (tester) async {
      final resource = _track(
        KortexResource<String>(() async => 'hello', immediate: false),
      );

      await tester.pumpWidget(_wrap(_shell(resource)));
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.byType(SearchPanel), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('hello'), findsOneWidget);

      await _unmountAndDispose(tester, resource);
    });
  });

  group('KortexPageShell scaffold', () {
    testWidgets(
      'useScaffold default renders Scaffold, AppBar, actions and FAB',
      (tester) async {
        var fabPressed = false;
        final resource = _track(
          KortexResource<String>(() async => 'hello', immediate: false),
        );

        await tester.pumpWidget(
          _wrap(
            _shell(
              resource,
              title: 'Home Page',
              actions: [
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: () {},
                  icon: const Icon(Icons.refresh),
                ),
              ],
              floatingActionButton: FloatingActionButton(
                onPressed: () => fabPressed = true,
                child: const Icon(Icons.add),
              ),
            ),
          ),
        );
        await resource.refresh();
        await tester.pumpAndSettle();

        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(AppBar), findsOneWidget);
        expect(find.text('Home Page'), findsOneWidget);
        expect(find.byTooltip('Refresh'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(find.text('hello'), findsOneWidget);

        await tester.tap(find.byType(FloatingActionButton));
        expect(fabPressed, isTrue);

        await _unmountAndDispose(tester, resource);
      },
    );

    testWidgets('useScaffold false renders no Scaffold, AppBar or FAB', (
      tester,
    ) async {
      final resource = _track(
        KortexResource<String>(() async => 'hello', immediate: false),
      );

      await tester.pumpWidget(
        _bareHost(
          _shell(
            resource,
            useScaffold: false,
            title: 'Hidden title',
            actions: [
              IconButton(
                tooltip: 'Hidden action',
                onPressed: () {},
                icon: const Icon(Icons.refresh),
              ),
            ],
            floatingActionButton: FloatingActionButton(
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();

      expect(find.byType(Scaffold), findsNothing);
      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text('Hidden title'), findsNothing);
      expect(find.byTooltip('Hidden action'), findsNothing);
      expect(find.text('hello'), findsOneWidget);

      await _unmountAndDispose(tester, resource);
    });
  });

  group('KortexPageShell ownership', () {
    testWidgets('unmount does not dispose resource, error or isBusy', (
      tester,
    ) async {
      final source = _FakeSource();
      final resource = _track(
        KortexResource<String>(source.load, immediate: false),
      );
      final signal = KortexSignal<String?>(null);
      addTearDown(signal.dispose);
      final busy = ValueNotifier<bool>(false);
      addTearDown(busy.dispose);

      await tester.pumpWidget(
        _wrap(
          _shell(
            resource,
            error: signal,
            isBusy: busy,
            errorBuilder: (context, error, stackTrace) => Text('$error'),
          ),
        ),
      );
      await resource.refresh();
      await tester.pumpAndSettle();
      expect(find.text('hello'), findsOneWidget);

      await tester.pumpWidget(_wrap(const SizedBox()));

      expect(resource.isDisposed, isFalse);
      expect(signal.isDisposed, isFalse);
      expect(busy.value, isFalse);

      // Still alive after unmount: signal and notifier remain usable.
      signal.value = 'still alive';
      busy.value = true;
      expect(signal.value, 'still alive');
      expect(busy.value, isTrue);

      resource.dispose();
      expect(resource.isDisposed, isTrue);
    });
  });
}
