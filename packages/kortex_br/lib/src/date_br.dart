/// Pure Dart Brazilian date and date-time formatting and parsing (`dd/MM/yyyy`).
abstract final class DateBr {
  static final RegExp _datePattern = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
  static final RegExp _dateTimePattern = RegExp(
    r'^(\d{2})/(\d{2})/(\d{4})\s+(\d{2}):(\d{2})$',
  );

  /// Formats [date] as `dd/MM/yyyy`.
  static String format(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString().padLeft(4, '0');
    return '$d/$m/$y';
  }

  /// Formats [dateTime] as `dd/MM/yyyy HH:mm`.
  static String formatDateTime(DateTime dateTime) {
    final h = dateTime.hour.toString().padLeft(2, '0');
    final min = dateTime.minute.toString().padLeft(2, '0');
    return '${format(dateTime)} $h:$min';
  }

  /// Parses a `dd/MM/yyyy` string, returning `null` if invalid or non-existent.
  static DateTime? tryParse(String? value) {
    if (value == null) return null;
    final match = _datePattern.firstMatch(value.trim());
    if (match == null) return null;

    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);

    return _buildValidatedDate(year, month, day);
  }

  /// Parses a `dd/MM/yyyy HH:mm` string, returning `null` if invalid.
  static DateTime? tryParseDateTime(String? value) {
    if (value == null) return null;
    final match = _dateTimePattern.firstMatch(value.trim());
    if (match == null) return null;

    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);
    final hour = int.parse(match.group(4)!);
    final minute = int.parse(match.group(5)!);

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return _buildValidatedDate(year, month, day, hour, minute);
  }

  /// Returns `true` when [value] is a valid `dd/MM/yyyy` calendar date.
  static bool isValid(String? value) => tryParse(value) != null;

  static DateTime? _buildValidatedDate(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) {
    if (year < 1 || month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final candidate = DateTime(year, month, day, hour, minute);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }
}
