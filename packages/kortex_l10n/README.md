# kortex_l10n

Localization package for Flutter applications in the Kortex ecosystem, featuring default messages in `pt_BR`, `en_US`, and `es_ES`, a reactive locale controller, and `BuildContext` helpers.

## Minimal setup in `MaterialApp`

```dart
import 'package:flutter/material.dart';
import 'package:kortex_l10n/kortex_l10n.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _localeController = KortexLocaleController();

  @override
  void dispose() {
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KortexLocalizationScope(
      controller: _localeController,
      child: ValueListenableBuilder<Locale>(
        valueListenable: _localeController,
        builder: (context, locale, _) {
          return MaterialApp(
            locale: locale,
            supportedLocales: KortexL10n.defaultSupportedLocales,
            localizationsDelegates: KortexL10n.defaultDelegates,
            localeResolutionCallback: KortexL10n.localeResolutionCallback,
            home: const HomePage(),
          );
        },
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.kortexL10n;
    return Scaffold(
      body: Center(
        child: Text('${l10n.save} (${context.currentLocale.toLanguageTag()})'),
      ),
    );
  }
}
```
