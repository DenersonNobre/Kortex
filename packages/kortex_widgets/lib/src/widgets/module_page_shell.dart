import 'package:flutter/material.dart';

import 'search_panel.dart';

class ModulePageShell extends StatelessWidget {
  const ModulePageShell({
    super.key,
    required this.title,
    required this.body,
    this.searchHint = 'Pesquisar...',
    this.searchController,
    this.onSearchChanged,
    this.actions = const [],
    this.errorText,
  });

  final String title;
  final Widget body;
  final String searchHint;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final List<Widget> actions;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ModuleTitle(title: title),
          const SizedBox(height: 12),
          _ModuleSearchBar(
            hintText: searchHint,
            controller: searchController,
            onChanged: onSearchChanged,
            actions: actions,
          ),
          if (errorText != null) ...[
            const SizedBox(height: 8),
            _ModuleErrorText(message: errorText!),
          ],
          const SizedBox(height: 16),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _ModuleTitle extends StatelessWidget {
  const _ModuleTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ModuleSearchBar extends StatelessWidget {
  const _ModuleSearchBar({
    required this.hintText,
    required this.controller,
    required this.onChanged,
    required this.actions,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SearchPanel(
              hintText: hintText,
              controller: controller,
              onChanged: onChanged,
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 12),
            ...actions,
          ],
        ],
      ),
    );
  }
}

class _ModuleErrorText extends StatelessWidget {
  const _ModuleErrorText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    );
  }
}
