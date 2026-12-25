/// Composition root da POC de tasks.
///
/// SRP: montar o `KortexScope` ligando stores, fachada de casos de uso e
/// controller. NAO faz: regra de negocio nem UI.
///
/// Patterns: Scoped Service Locator (sempre via `BuildContext`).
/// Dependencias: Flutter + `kortex` + camada `features` da POC.
library;

import 'package:flutter/material.dart';
import 'package:kortex_lib/kortex_lib.dart';

import '../modules/tasks/data/category_store.dart';
import '../modules/tasks/data/task_store.dart';
import '../modules/tasks/features/presentation/tasks_usecases.dart';
import '../modules/tasks/features/presentation/tasks_controller.dart';
import '../modules/tasks/features/presentation/tasks_page.dart';

import 'themes/app_theme.dart';

/// Monta o app da POC com o escopo raiz.
Widget createTasksApp() => KortexScope(
  providers: [
    KortexProvider<CategoryStore>(create: (_) => CategoryStore()),
    KortexProvider<TaskStore>(create: (_) => TaskStore()),
    KortexProvider<ITaskUseCases>(
      create: (scope) => TasksUseCases(
        tasks: scope.read<TaskStore>(),
        categories: scope.read<CategoryStore>(),
      ),
    ),
    KortexProvider<TasksController>(
      create: (scope) => TasksController(scope.read<ITaskUseCases>())
        ..refreshCategories()
        ..refresh(),
    ),
  ],
  child: MaterialApp(theme: AppTheme.light, home: const TasksPage()),
);

/// Entrada do app da POC.
void main() => runApp(createTasksApp());
