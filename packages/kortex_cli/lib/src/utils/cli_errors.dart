import 'dart:io';

/// Raised when the CLI receives invalid usage; mapped to exit 64.
class KortexUsageError implements Exception {
  const KortexUsageError(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Raised when a filesystem operation fails; mapped to exit 74.
class KortexIoError implements IOException {
  const KortexIoError(this.message);

  final String message;

  @override
  String toString() => message;
}
