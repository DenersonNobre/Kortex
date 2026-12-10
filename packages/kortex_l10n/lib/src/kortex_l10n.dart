import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/kortex_localizations.dart';

/// Default localization configuration and utilities for Kortex apps.
abstract final class KortexL10n {
  /// Default locale used when the system locale is not supported.
  static const Locale fallbackLocale = Locale('pt', 'BR');

  /// Locales supported by default by the `kortex_l10n` package.
  static const List<Locale> defaultSupportedLocales = <Locale>[
    Locale('pt', 'BR'),
    Locale('en', 'US'),
    Locale('es', 'ES'),
  ];

  /// Default delegates including [KortexLocalizations.delegate] and Flutter's
  /// global delegates (Material, Widgets, and Cupertino).
  static const List<LocalizationsDelegate<dynamic>> defaultDelegates =
      <LocalizationsDelegate<dynamic>>[
        KortexLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ];

  /// Combines [appDelegates] with [defaultDelegates], keeping application
  /// delegates first and avoiding duplicates.
  static List<LocalizationsDelegate<dynamic>> mergeDelegates(
    List<LocalizationsDelegate<dynamic>> appDelegates,
  ) {
    final merged = <LocalizationsDelegate<dynamic>>[...appDelegates];
    for (final delegate in defaultDelegates) {
      if (!merged.contains(delegate)) {
        merged.add(delegate);
      }
    }
    return List<LocalizationsDelegate<dynamic>>.unmodifiable(merged);
  }

  /// Resolves the best supported [Locale] from the requested [locale].
  ///
  /// Prioritizes exact match (`languageCode` and `countryCode`), then
  /// `languageCode` match, and finally [fallbackLocale].
  static Locale localeResolutionCallback(
    Locale? locale,
    Iterable<Locale> supportedLocales,
  ) {
    if (locale != null) {
      for (final supported in supportedLocales) {
        if (supported.languageCode == locale.languageCode &&
            supported.countryCode == locale.countryCode) {
          return supported;
        }
      }
      for (final supported in supportedLocales) {
        if (supported.languageCode == locale.languageCode) {
          return supported;
        }
      }
    }
    return supportedLocales.contains(fallbackLocale)
        ? fallbackLocale
        : (supportedLocales.isNotEmpty
              ? supportedLocales.first
              : fallbackLocale);
  }
}
