import 'package:flutter/widgets.dart';

import 'kortex_locale_controller.dart';
import 'kortex_localization_scope.dart';
import 'l10n/kortex_localizations.dart';

/// Convenience extensions on [BuildContext] for Kortex localization.
extension KortexL10nContext on BuildContext {
  /// Returns the [KortexLocalizations] translations for the current context.
  KortexLocalizations get kortexL10n {
    final localizations = KortexLocalizations.of(this);
    if (localizations == null) {
      throw FlutterError(
        'KortexLocalizations not found in BuildContext. '
        'Ensure KortexL10n.defaultDelegates (or KortexLocalizations.delegate) '
        'is configured in MaterialApp.localizationsDelegates.',
      );
    }
    return localizations;
  }

  /// Returns the active [Locale] in the current [BuildContext].
  Locale get currentLocale => Localizations.localeOf(this);

  /// Returns the [KortexLocaleController] associated with the current context.
  KortexLocaleController get localeController =>
      KortexLocalizationScope.of(this);

  /// Updates the active [Locale] without subscribing the context to rebuilds.
  void setLocale(Locale locale) =>
      KortexLocalizationScope.readOf(this).setLocale(locale);
}
