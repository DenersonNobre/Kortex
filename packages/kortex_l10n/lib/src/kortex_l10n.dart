import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/kortex_localizations.dart';

/// Configuração e utilitários padrão de localização para apps Kortex.
abstract final class KortexL10n {
  /// Locale padrão usado quando o locale do sistema não é suportado.
  static const Locale fallbackLocale = Locale('pt', 'BR');

  /// Locales suportados por padrão pelo pacote `kortex_l10n`.
  static const List<Locale> defaultSupportedLocales = <Locale>[
    Locale('pt', 'BR'),
    Locale('en', 'US'),
    Locale('es', 'ES'),
  ];

  /// Delegates padrão incluindo [KortexLocalizations.delegate] e os delegates
  /// globais do Flutter (Material, Widgets e Cupertino).
  static const List<LocalizationsDelegate<dynamic>> defaultDelegates =
      <LocalizationsDelegate<dynamic>>[
    KortexLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  /// Combina [appDelegates] com [defaultDelegates], mantendo os delegates da
  /// aplicação primeiro e evitando duplicatas.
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

  /// Resolve o melhor [Locale] suportado a partir do [locale] requisitado.
  ///
  /// Prioriza correspondência exata (`languageCode` e `countryCode`), depois
  /// correspondência por `languageCode` e por fim [fallbackLocale].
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
