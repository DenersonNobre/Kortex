import 'dart:io';

/// Zero-dependency ANSI color helper for `kortex_cli` terminal output.
class KortexCliColors {
  KortexCliColors._();

  static bool noColorFlag = false;

  static bool get _enabled {
    if (noColorFlag) return false;
    if (Platform.environment.containsKey('NO_COLOR')) return false;
    try {
      return stdout.supportsAnsiEscapes;
    } catch (_) {
      return false;
    }
  }

  static String green(String text) => _wrap('\x1B[32m', text);
  static String yellow(String text) => _wrap('\x1B[33m', text);
  static String red(String text) => _wrap('\x1B[31m', text);
  static String cyan(String text) => _wrap('\x1B[36m', text);
  static String bold(String text) => _wrap('\x1B[1m', text);

  static String _wrap(String code, String text) =>
      _enabled ? '$code$text\x1B[0m' : text;
}
