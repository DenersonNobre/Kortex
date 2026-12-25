## 0.2.2

- Deprecate legacy non-AEAD SecretCipher and pin test dev dependencies.

# Changelog — kortex_core

## [0.2.1] - 2026-12-23

### Added
- `Go<T, E>` tuple typedef and `GoResultX.toGo()` extension on `IResult<T, F>` for pure `domain/` functions.

## [0.2.0] - 2026-12-11

### Added
- `ResultGuard`, `FailureCause`, `IAuthPort`, `ISyncCursorStore`, `KortexIncrementalSync` and `WriteResult`.

## [Unreleased]

### Fixed
- `AsyncCache`: a load superseded by `invalidate()` while in progress no longer repopulates the cache. The cache now tracks a monotonic generation, so an invalidated entry can only be replaced by a load started after the invalidation (UC-17.02).

## [0.1.2] - 2026-12-08

### Added
- `KortexRequestId` (16-character lowercase hexadecimal correlation ID generator and `X-Request-Id` header constant).
- `KortexTraceEvent` (lightweight structured telemetry event with automatic redaction of sensitive context keys).

## [0.1.1] - 2026-11-27

### Added
- `LogCorrelation`, `FileLogSink` (with rotation), `BufferedLogSink`, and `AnsiTextLogFormatter`.

### Changed
- Removed `kortex` and `kortex_forms` dependencies by moving `credentials` to `kortex_forms`.

## [0.1.0] - 2026-11-26

### Added
- Extracted `core/` from `kortex_lib` without `http` or `sqflite` (`UC-13.01`).
