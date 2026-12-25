## 0.4.0

- Promote kortex to the umbrella package re-exporting kortex_state and all ecosystem packages.

# Changelog — kortex_lib

## [0.2.2] - 2026-12-23

### Added
- Re-export `kortex_firebase` (`^0.2.0`), `kortex_l10n` (`^0.1.0`), and `kortex_persist` (`^0.1.1`) so the umbrella barrel covers all twelve runtime Kortex packages.

## [0.2.1] - 2026-12-23

### Added
- Re-export `kortex_br` (`^0.2.2`) from the umbrella barrel.

## [0.2.0] - 2026-12-23

### Added
- Re-export `kortex_supabase` (`^0.2.0`) from the umbrella barrel.

### Changed
- Update `kortex` constraint to `^0.3.1` and `kortex_core` to `^0.2.1`.

## [0.1.4] - 2026-12-11

### Changed
- Update `kortex` constraint to `^0.3.0` and `kortex_core` to `^0.2.0`.

## [0.1.3] - 2026-12-10

### Added

- Re-export `kortex_router` and `kortex_widgets` from the umbrella barrel, with the corresponding dependencies (`kortex_router: ^0.1.0`, `kortex_widgets: ^0.2.2`).

## [0.1.2] - 2026-11-27

### Removed (breaking)

- `brlib/` and `widgets/` internal libraries removed entirely; migrated to `kortex_br` (pure Dart validators/formatters) and `kortex_widgets` (`src/br/` + `src/widgets/`) — see EPIC11. Consumers must switch imports to the new packages (this supersedes the deprecation notice previously listed here).

## [0.1.1] - 2026-11-23

### Added

- Static `validate(String? source, [String message])` helpers on `CpfValidator`, `CnpjValidator`, `CepValidator`, `PhoneBrValidator`, and `UfValidator` for direct compatibility with `kortex_forms` and `TextFormField`.

## [0.1.0] - 2026-11-23

### Added

- Initial release bundling `brlib`, `core`, `rest`, `sqlite`, and `widgets` with `package:kortex/kortex.dart` re-exported from `package:kortex_lib/kortex_lib.dart`.
