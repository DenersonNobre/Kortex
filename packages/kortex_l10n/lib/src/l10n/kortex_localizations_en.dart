// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'kortex_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class KortexLocalizationsEn extends KortexLocalizations {
  KortexLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get search => 'Search';

  @override
  String get loading => 'Loading...';

  @override
  String get emptyState => 'No items found.';

  @override
  String get genericError => 'An unexpected error occurred. Please try again.';

  @override
  String get networkError =>
      'Connection failed. Check your internet and try again.';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidDate => 'Enter a valid date.';

  @override
  String get invalidDocument => 'Enter a valid document.';

  @override
  String minLength(int min) {
    return 'Must be at least $min characters.';
  }

  @override
  String maxLength(int max) {
    return 'Must be at most $max characters.';
  }

  @override
  String passwordTooShort(int min) {
    return 'Password must be at least $min characters.';
  }
}
