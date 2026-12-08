import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'kortex_l10n.dart';

/// Controlador reativo de [Locale] baseado em [ValueNotifier].
class KortexLocaleController extends ValueNotifier<Locale> {
  /// Cria um [KortexLocaleController].
  ///
  /// Quando [initialLocale] não é informado, usa o locale do sistema
  /// (`PlatformDispatcher.instance.locale`) caso seja suportado em
  /// [supportedLocales], ou [fallbackLocale] caso contrário.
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

  /// Locale de fallback configurado para este controlador.
  final Locale fallbackLocale;

  /// Callback opcional invocado sempre que o locale é alterado.
  final void Function(Locale locale)? onLocaleChanged;

  /// Lista imutável de locales suportados por este controlador.
  List<Locale> get supportedLocales => _supportedLocales;

  /// Atualiza o locale ativo e notifica ouvintes e [onLocaleChanged].
  void setLocale(Locale locale) {
    if (value == locale) {
      return;
    }
    value = locale;
    onLocaleChanged?.call(locale);
  }

  /// Restaura o locale ativo para o locale atual do sistema (com fallback).
  void resetToSystemLocale() {
    final resolved = KortexL10n.localeResolutionCallback(
      PlatformDispatcher.instance.locale,
      _supportedLocales,
    );
    setLocale(resolved);
  }
}
