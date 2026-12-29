## Unreleased

- Add an interactive `kortex create` wizard when no app name is provided.

## 0.2.1

- Update app and module scaffolding templates to canonical kortex umbrella standard.

# Changelog — kortex_cli

## [0.2.0] - 2026-12-11

### Added
- `kortex init` initializes a Kortex scaffold in the current directory.
- `kortex feature` and `kortex page` generate feature-first slices.
- `kortex create` generates a Flutter project with Kortex bootstrap, themes, routes, home module, and tests.
- Add `--dry-run`, `--platforms`, `--org`, `--no-flutter-create`, and `--no-pub` options.

### Fixed
- Reject output paths that traverse symbolic links or directory junctions, including before and after parent directory creation.

## [0.1.1] - 2026-12-11

### Changed
- Standardize feature-first scaffold and Kortex counter template.

## [0.1.0] - 2026-11-27

### Added
- `kortex create <app_name>` para scaffolding da estrutura base (`main.dart`, `app/`, `app/routes/`).
- `kortex module <module_name>` para scaffolding de fatia vertical (`domain/`, `data/`, `features/`, `ui/` com `StatelessWidget` + `IKortexController` + `KortexScope`).
