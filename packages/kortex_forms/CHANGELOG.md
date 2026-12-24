# Changelog — kortex_forms

## [Unreleased]

### Added
- Optional fluent chaining directly on `KortexField<T>` via `add()` and typed extensions (`String`, `num`, `List<E>`, generic `equals`, and `notNull` on nullable fields).
- `KortexFieldExtension.kortexField()` on non-null values with `required`, `validators`, and `autoValidate` options (required is prepended for `String` fields).
- `autoValidate` option on `KortexField` and the `kortexField` shortcut to revalidate on every value change without requiring `touched`.
- Direct validation shortcuts (`kortexRequired`, `kortexEmail`, `kortexMin`, `kortexNotEmpty`, `kortexNotNull`, and others) returning `KortexValidator<T>` without calling `.build()`.

## [0.2.2] - 2026-12-11

### Changed
- Update `kortex` constraint to `^0.3.0` and document sync-only validation scope.

## [0.2.1] - 2026-12-02

### Changed
- Translate `README.md` to English.

## [0.2.0] - 2026-12-02

### Added
- Credit card validator with Luhn algorithm check and card brand detection.

## [0.1.2] - 2026-11-27

### Added
- `kortex_credentials.dart` (`Email`, `Senha` VOs) moved from `kortex_core`.

### Fixed
- `KortexField.reset()` now distinguishes omitted argument from explicit `null` on nullable fields (`UC-10.03`).

## [0.1.1] - 2026-11-23

### Added

- `KortexValidatorBuilder<T>` / `kortexValidator<T>()` with fluent string rules (`required`, `minLength`, `maxLength`, `email`, `pattern`, `must`, `use`, `build`).

## [0.1.0] - 2026-11-23

### Added

- `KortexField<T>` / `kortexField<T>()` with synchronous validators, `touched`/`dirty` tracking, `validate()`, `reset()`, and `dispose()`.
- `KortexForm` / `kortexForm()` for coordinated multi-field validation, reset, and disposal.
