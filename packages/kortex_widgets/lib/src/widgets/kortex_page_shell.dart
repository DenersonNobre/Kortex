import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kortex_state/kortex_state.dart';

import 'busy_overlay.dart';
import 'search_panel.dart';
import 'state_views.dart';

/// Composable page scaffold over a caller-owned [KortexResource].
///
/// SRP: render [resource] through [KortexResourceBuilder] (loading, error
/// with retry, empty or data) inside an optional [Scaffold], with optional
/// search bar, busy overlay and SnackBar driven by [error]. It does NOT
/// create, load, retry on its own nor dispose [resource], [error] or
/// [isBusy] (the caller owns them; unmount keeps them alive).
class KortexPageShell<T> extends StatelessWidget {
  /// Creates the page shell over a caller-owned [resource].
  const KortexPageShell({
    super.key,
    required this.resource,
    required this.dataBuilder,
    this.useScaffold = true,
    this.title,
    this.actions = const [],
    this.floatingActionButton,
    this.error,
    this.isBusy,
    this.onSearchChanged,
    this.searchHint = 'Search...',
    this.searchController,
    this.loadingBuilder,
    this.errorBuilder,
    this.onRetry,
    this.retryLabel = 'Retry',
    this.isEmpty,
    this.emptyBuilder,
    this.emptyTitle = 'No items',
  });

  /// Async state source (owned and disposed by the caller).
  final KortexResource<T> resource;

  /// Builds the content for the loaded [value] when not empty.
  final KortexDataWidgetBuilder<T> dataBuilder;

  /// Whether to wrap the content in a [Scaffold] with an [AppBar].
  final bool useScaffold;

  /// Title shown in the [AppBar] when [useScaffold] is true.
  final String? title;

  /// Action widgets shown in the [AppBar] when [useScaffold] is true.
  final List<Widget> actions;

  /// Floating action button shown when [useScaffold] is true.
  final Widget? floatingActionButton;

  /// Signal whose non-empty messages are shown as a [SnackBar].
  ///
  /// Accepts any [IKortex] of `String?` (a `KortexSignal<String>` fits by
  /// covariance). Owned by the caller; unmount does not dispose it.
  final IKortex<String?>? error;

  /// Busy flag driving a [BusyOverlay] when provided.
  final ValueListenable<bool>? isBusy;

  /// Shows a [SearchPanel] when provided; receives every text change.
  final ValueChanged<String>? onSearchChanged;

  /// Hint text of the search field.
  final String searchHint;

  /// Controller of the search field (owned by the caller).
  final TextEditingController? searchController;

  /// Overrides the loading branch (defaults to [Loading]).
  final WidgetBuilder? loadingBuilder;

  /// Overrides the error branch (defaults to [ErrorRetryView]).
  final KortexErrorWidgetBuilder? errorBuilder;

  /// Retry action; when null, retry calls `resource.refresh()`.
  final VoidCallback? onRetry;

  /// Tooltip label of the default retry affordance.
  final String retryLabel;

  /// Predicate that renders the empty branch when it returns true.
  final bool Function(T value)? isEmpty;

  /// Overrides the empty branch (defaults to [EmptyState]).
  final WidgetBuilder? emptyBuilder;

  /// Title of the default [EmptyState].
  final String emptyTitle;

  @override
  Widget build(BuildContext context) {
    Widget content = KortexResourceBuilder<T>(
      resource: resource,
      loading: (context) => loadingBuilder?.call(context) ?? const Loading(),
      error: (context, failure, stackTrace) {
        final custom = errorBuilder;
        if (custom != null) return custom(context, failure, stackTrace);
        return ErrorRetryView(
          message: failure.toString(),
          onRetry: onRetry ?? () => unawaited(resource.refresh()),
          retryTooltip: retryLabel,
        );
      },
      data: (context, value) {
        final isEmptyValue = isEmpty;
        if (isEmptyValue != null && isEmptyValue(value)) {
          final custom = emptyBuilder;
          if (custom != null) return custom(context);
          return EmptyState(title: emptyTitle);
        }
        return dataBuilder(context, value);
      },
    );

    final search = onSearchChanged;
    if (search != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchPanel(
            hintText: searchHint,
            controller: searchController,
            onChanged: search,
          ),
          Expanded(child: content),
        ],
      );
    }

    final busy = isBusy;
    if (busy != null) {
      content = BusyOverlay(isBusy: busy, child: content);
    }

    final errorSignal = error;
    if (errorSignal != null) {
      content = KortexListener<String>(
        watch: () => errorSignal.value ?? '',
        listener: (listenerContext, message) {
          if (message.isEmpty) return;
          ScaffoldMessenger.of(listenerContext)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
        child: content,
      );
    }

    if (!useScaffold) return content;

    final appBarTitle = title;
    return Scaffold(
      appBar: AppBar(
        title: appBarTitle == null ? null : Text(appBarTitle),
        actions: actions,
      ),
      floatingActionButton: floatingActionButton,
      body: content,
    );
  }
}
