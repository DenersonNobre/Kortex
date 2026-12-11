/// Exit codes returned by the `kortex` CLI executable.
///
/// Keep this map in sync with the package README.
abstract final class KortexExitCodes {
  /// Command succeeded.
  static const int success = 0;

  /// Invalid usage: unknown command, missing arguments, unsafe name or
  /// path traversal attempt.
  static const int usageError = 64;

  /// Filesystem failure: I/O error or existing target without `--force`.
  static const int ioError = 74;
}
