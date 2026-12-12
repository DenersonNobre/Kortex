# kortex_cli

Pure-Dart CLI for scaffolding Kortex apps and modules (**Kortex-first**: `kortex_lib`, `KortexRouter`/`kortex_router`, `KortexScope`, `IKortexController`, `KortexWatch`, declarative routes, and tests).

## Installation

```powershell
dart pub global activate kortex_cli
```

Or run directly from the monorepo:

```powershell
dart run packages/kortex_cli/bin/kortex.dart help
```

## Commands

| Command | Description |
| --- | --- |
| `kortex create <app_name>` | Creates the base app structure in `<app_name>/` |
| `kortex init [app_name]` | Initializes the same Kortex structure in the current directory (non-destructive by default) |
| `kortex module <module_name> [entity]` | Creates a feature-first module (base + initial feature) in `lib/modules/<module_name>/` |
| `kortex feature <module_name> <feature_name> [entity]` | Adds a new feature inside `lib/modules/<module_name>/features/<feature_name>/` |
| `kortex page <module_name> <page_name> [entity]` | Alias that creates a feature/view in `lib/modules/<module_name>/features/<page_name>/` |
| `kortex help` | Shows command help |

## Generated structure

### `kortex create meu_app` / `kortex init`

`kortex create` runs `flutter create` first (generating native platform runners, `.gitignore`, `.metadata`, `analysis_options.yaml`, and `README.md`), overlays the Kortex architecture, and runs `flutter pub get`.

Generates the Flutter default counter app UX, adapted to Kortex (same UI/behavior, state managed by Kortex):

```text
meu_app/
├── android/ ios/ web/ windows/   # Generated via `flutter create`
├── analysis_options.yaml         # Includes package:flutter_lints/flutter.yaml
├── pubspec.yaml                  # Base dependency: kortex_lib + uses-material-design
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart              # KortexPage<AppController> + MaterialApp.router
│   │   ├── app_bootstrap.dart    # AppBootstrap.run / buildRoot (ErrorBoundary + KortexScope)
│   │   ├── app_controller.dart   # IKortexController + ThemeMode signal + toggleTheme
│   │   ├── routes/
│   │   │   ├── app_routes.dart
│   │   │   └── app_router.dart   # KortexRouter + KortexRoute -> HomeContext.page()
│   │   └── themes/
│   │       ├── app_colors.dart
│   │       ├── app_theme.dart
│   │       ├── light_theme.dart
│   │       └── dark_theme.dart
│   ├── core/
│   │   └── core.dart
│   └── modules/
│       └── home/
│           ├── home_context.dart # Composition root (KortexScope + HomeController)
│           └── features/
│               └── counter/
│                   ├── home_controller.dart  # IKortexController + KortexSignal
│                   └── home_page.dart        # Default Flutter counter UI (Kortex-adapted)
└── test/
    └── widget_test.dart          # Default counter smoke test
```

Available options: `--force`, `--dry-run`, `--platforms=<list>`, `--org=<org>`, `--no-flutter-create`, `--no-pub`.

### `kortex module clientes`

Creates the module base plus the initial `listar_clientes` feature:

```text
lib/modules/clientes/
├── clientes_context.dart
├── data/
│   └── cliente_repository.dart
├── domain/
│   └── cliente.dart
└── features/
    └── listar_clientes/
        ├── listar_clientes_controller.dart
        ├── listar_clientes_view.dart
        ├── listar_clientes_usecases.dart
        └── usecases/
            └── listar_clientes.dart
```

### `kortex feature clientes salvar_cliente`

Adds a new feature to an existing module:

```text
lib/modules/clientes/features/salvar_cliente/
├── salvar_cliente_controller.dart
├── salvar_cliente_view.dart
├── salvar_cliente_usecases.dart
└── usecases/
    └── salvar_cliente.dart
```

## Conventions

- **Kortex-first**: generated code uses `kortex_lib`, `KortexScope`/`KortexProvider`, `IKortexController`, `KortexWatch`, and `KortexRouter`.
- **Feature-first**: each feature keeps its controller, view, use-case facade, and use cases together.
- **Composition root**: `<module>_context.dart` wires repository, use cases, controller, scope, and view.
- **Qualified names**: files are prefixed by the feature name (e.g. `listar_clientes_controller.dart`) for easy search.
- **No CQRS file prefix**: use-case files use intent names (`listar_clientes.dart`, `salvar_cliente.dart`), not `qry_`/`com_` prefixes.

## Exit codes

| Code | Meaning |
| :--- | :--- |
| `0` | Success. |
| `64` | Usage error: invalid command, missing arguments, path traversal attempt, or invalid name. |
| `74` | I/O error: existing target without `--force`, or failure while writing generated files. |

## `--force` and name restrictions

By default, commands **never** overwrite existing files: a pre-flight check fails with exit code `74` before touching the disk. Pass `--force` to allow overwriting.

Names and path segments are validated against `[a-zA-Z0-9_-]+`. Segments containing `..`, absolute paths, and existing symbolic links or directory junctions in an output path are rejected before writing. The writer repeats this check around directory creation. This protects against pre-existing links; it does not prevent another local process from changing directories between validation and the write.
