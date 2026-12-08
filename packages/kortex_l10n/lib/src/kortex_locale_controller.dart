import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'kortex_l10n.dart';

/// Reactive [Locale] controller based on [ValueNotifier].
class KortexLocaleController extends ValueNotifier<Locale> {
  /// Creates a [KortexLocaleController].
  ///
  /// When [initialLocale] is not provided, uses the system locale
  /// (`PlatformDispatcher.instance.locale`) if supported in
  /// [supportedLocales], or [fallbackLocale] otherwise.
  KortexLocaleController({
    Locale? initialLocale,
    List<Locale> supportedLocales = KortexL10n.defaultSupportedLocales,
    this.fallbackLocale = KortexL10n.fallbackLocale,
    this.onLocaleChanged,
  })  : _supportedLocales = List<Locale>.unmodifiable(supportedLocales),
        super(
          initialLocale ??
              KortexL10n.localeResolutionCallback(
                PlatformDispatcher.instance.locale,
                supportedLocales,
              ),
        );

  final List<Locale> _supportedLocales;

  /// Fallback locale configured for this controller.
  final Locale fallbackLocale;

  /// Optional callback invoked whenever the locale changes.
  final void Function(Locale locale)? onLocaleChanged;

  /// Immutable list of locales supported by this controller.
  List<Locale> get supportedLocales => _supportedLocales;

  /// Updates the active locale and notifies listeners and [onLocaleChanged].
  void setLocale(Locale locale) {
    if (value == locale) {
      return;
    }
    value = locale;
    onLocaleChanged?.call(locale);
  }

  /// Restores the active locale to the current system locale (with fallback).
  void resetToSystemLocale() {
    final resolved = KortexL10n.localeResolutionCallback(
      PlatformDispatcher.instance.locale,
      _supportedLocales,
    );
    setLocale(resolved);
  }
}
