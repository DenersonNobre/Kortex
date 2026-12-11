# Changelog — kortex_rest

## [0.1.1] - 2026-12-11

### Changed
- Update `kortex_core` constraint to `^0.2.0`.

## [Unreleased]

### Fixed
- The `resource` path segment is validated against `^[A-Za-z0-9_-]+$` at datasource construction, so a resource containing `/`, `..` or spaces can no longer produce an unexpected request path (`UC-17.04`).
- `readById` now fails with an `InfrastructureFailure` when a `200` response carries a body that is not a JSON object, instead of reporting it as "not found" (`UC-17.04`).
- Transport timeouts are mapped to `TimeoutFailure` (`FailureCode.timeout`) instead of a generic infrastructure failure (`UC-17.04`).

### Changed
- The timeout contract is now explicit: the caller's wait is interrupted and a `TimeoutException` is reported, but the underlying request is **not** cancelled — `package:http` exposes no abort handle (`UC-17.04`).
- The `ClientStack` documentation now matches the real composition order (`CircuitBreaker → Retry → Auth → Logging → base`) (`UC-17.04`).

## [0.1.0] - 2026-11-26

### Added
- Extracted `rest/` from `kortex_lib` depending only on `http` and `kortex_core` (`UC-13.02`).
