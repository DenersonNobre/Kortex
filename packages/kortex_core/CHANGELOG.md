# Changelog — kortex_core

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
