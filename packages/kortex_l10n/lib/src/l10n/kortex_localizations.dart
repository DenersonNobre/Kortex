import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'kortex_localizations_en.dart';
import 'kortex_localizations_es.dart';
import 'kortex_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of KortexLocalizations
/// returned by `KortexLocalizations.of(context)`.
///
/// Applications need to include `KortexLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/kortex_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: KortexLocalizations.localizationsDelegates,
///   supportedLocales: KortexLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the KortexLocalizations.supportedLocales
/// property.
abstract class KortexLocalizations {
  KortexLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static KortexLocalizations? of(BuildContext context) {
    return Localizations.of<KortexLocalizations>(context, KortexLocalizations);
  }

  static const LocalizationsDelegate<KortexLocalizations> delegate =
      _KortexLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// Rótulo do botão de salvar
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// Rótulo do botão de cancelar
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// Rótulo do botão de confirmar
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// Rótulo do botão de excluir
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get delete;

  /// Rótulo do botão de editar
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// Rótulo do botão de fechar
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// Rótulo do botão para tentar novamente
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get retry;

  /// Rótulo ou placeholder de busca
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get search;

  /// Mensagem exibida durante carregamento
  ///
  /// In pt, this message translates to:
  /// **'Carregando...'**
  String get loading;

  /// Mensagem exibida quando não há dados
  ///
  /// In pt, this message translates to:
  /// **'Nenhum item encontrado.'**
  String get emptyState;

  /// Mensagem padrão para erro genérico
  ///
  /// In pt, this message translates to:
  /// **'Ocorreu um erro inesperado. Tente novamente.'**
  String get genericError;

  /// Mensagem para erro de rede ou conectividade
  ///
  /// In pt, this message translates to:
  /// **'Falha de conexão. Verifique sua internet e tente novamente.'**
  String get networkError;

  /// Erro de validação para campo obrigatório
  ///
  /// In pt, this message translates to:
  /// **'Este campo é obrigatório.'**
  String get requiredField;

  /// Erro de validação para e-mail inválido
  ///
  /// In pt, this message translates to:
  /// **'Informe um e-mail válido.'**
  String get invalidEmail;

  /// Erro de validação para data inválida
  ///
  /// In pt, this message translates to:
  /// **'Informe uma data válida.'**
  String get invalidDate;

  /// Erro de validação para documento inválido (CPF/CNPJ)
  ///
  /// In pt, this message translates to:
  /// **'Informe um documento válido.'**
  String get invalidDocument;

  /// Erro de validação para tamanho mínimo de texto
  ///
  /// In pt, this message translates to:
  /// **'Deve ter pelo menos {min} caracteres.'**
  String minLength(int min);

  /// Erro de validação para tamanho máximo de texto
  ///
  /// In pt, this message translates to:
  /// **'Deve ter no máximo {max} caracteres.'**
  String maxLength(int max);

  /// Erro de validação para senha curta
  ///
  /// In pt, this message translates to:
  /// **'A senha deve ter pelo menos {min} caracteres.'**
  String passwordTooShort(int min);
}

class _KortexLocalizationsDelegate
    extends LocalizationsDelegate<KortexLocalizations> {
  const _KortexLocalizationsDelegate();

  @override
  Future<KortexLocalizations> load(Locale locale) {
    return SynchronousFuture<KortexLocalizations>(
      lookupKortexLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_KortexLocalizationsDelegate old) => false;
}

KortexLocalizations lookupKortexLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return KortexLocalizationsEn();
    case 'es':
      return KortexLocalizationsEs();
    case 'pt':
      return KortexLocalizationsPt();
  }

  throw FlutterError(
    'KortexLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
