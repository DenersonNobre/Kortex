import 'package:flutter/widgets.dart';

import 'kortex_locale_controller.dart';
import 'kortex_localization_scope.dart';
import 'l10n/kortex_localizations.dart';

/// Extensões de conveniência em [BuildContext] para localização Kortex.
extension KortexL10nContext on BuildContext {
  /// Retorna as traduções de [KortexLocalizations] para o contexto atual.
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

  /// Retorna o [Locale] ativo no [BuildContext] atual.
  Locale get currentLocale => Localizations.localeOf(this);

  /// Retorna o [KortexLocaleController] associado ao contexto atual.
  KortexLocaleController get localeController =>
      KortexLocalizationScope.of(this);

  /// Atualiza o [Locale] ativo sem inscrever o contexto para rebuilds.
  void setLocale(Locale locale) =>
      KortexLocalizationScope.readOf(this).setLocale(locale);
}
