/// Entry point composition for the tasks demo app.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/tasks/features/.index.dart';
import '../modules/tasks/tasks_context.dart';
import 'themes/app_theme.dart';

/// Creates the tasks demo app.
Widget createTasksApp() => KortexScope(
  providers: [
    ...TasksModule().providers,
    KortexProvider<TasksController>(
      create: (scope) => TasksController(scope.read<ITaskUseCases>())
        ..refreshCategories()
        ..refresh(),
    ),
  ],
  child: MaterialApp(theme: AppTheme.light, home: const TasksPage()),
);
