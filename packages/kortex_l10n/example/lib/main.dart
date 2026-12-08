import 'package:flutter/material.dart';
import 'package:kortex_l10n/kortex_l10n.dart';

void main() {
  runApp(const KortexL10nExampleApp());
}

class KortexL10nExampleApp extends StatefulWidget {
  const KortexL10nExampleApp({super.key});

  @override
  State<KortexL10nExampleApp> createState() => _KortexL10nExampleAppState();
}

class _KortexL10nExampleAppState extends State<KortexL10nExampleApp> {
  final _controller = KortexLocaleController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KortexLocalizationScope(
      controller: _controller,
      child: ValueListenableBuilder<Locale>(
        valueListenable: _controller,
        builder: (context, locale, _) {
          return MaterialApp(
            title: 'Kortex L10n Example',
            locale: locale,
            supportedLocales: KortexL10n.defaultSupportedLocales,
            localizationsDelegates: KortexL10n.defaultDelegates,
            localeResolutionCallback: KortexL10n.localeResolutionCallback,
            home: const ExampleHomePage(),
          );
        },
      ),
    );
  }
}

class ExampleHomePage extends StatelessWidget {
  const ExampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.kortexL10n;

    return Scaffold(
      appBar: AppBar(
        title: Text('kortex_l10n (${context.currentLocale.toLanguageTag()})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              children: <Widget>[
                FilledButton(
                  onPressed: () => context.setLocale(const Locale('pt', 'BR')),
                  child: const Text('PT-BR'),
                ),
                FilledButton(
                  onPressed: () => context.setLocale(const Locale('en', 'US')),
                  child: const Text('EN-US'),
                ),
                FilledButton(
                  onPressed: () => context.setLocale(const Locale('es', 'ES')),
                  child: const Text('ES-ES'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('${l10n.save} | ${l10n.cancel} | ${l10n.confirm}'),
            const SizedBox(height: 8),
            Text(l10n.loading),
            const SizedBox(height: 8),
            Text(l10n.minLength(6)),
            const SizedBox(height: 8),
            Text(l10n.passwordTooShort(8)),
          ],
        ),
      ),
    );
  }
}
