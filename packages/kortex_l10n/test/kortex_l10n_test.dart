import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_l10n/kortex_l10n.dart';

void main() {
  group('KortexL10n', () {
    test('exposes defaultSupportedLocales and defaultDelegates', () {
      expect(KortexL10n.defaultSupportedLocales, const <Locale>[
        Locale('pt', 'BR'),
        Locale('en', 'US'),
        Locale('es', 'ES'),
      ]);
      expect(
        KortexL10n.defaultDelegates,
        contains(KortexLocalizations.delegate),
      );
      expect(KortexL10n.defaultDelegates.length, 4);
    });

    test('mergeDelegates keeps app delegates first without duplicates', () {
      const customDelegate = _DummyDelegate();
      final merged = KortexL10n.mergeDelegates(<LocalizationsDelegate<dynamic>>[
        customDelegate,
        KortexLocalizations.delegate,
      ]);

      expect(merged.first, same(customDelegate));
      expect(merged.where((d) => d == KortexLocalizations.delegate).length, 1);
      expect(merged.length, 5);
    });

    test('localeResolutionCallback resolves exact, language, and fallback', () {
      expect(
        KortexL10n.localeResolutionCallback(
          const Locale('en', 'US'),
          KortexL10n.defaultSupportedLocales,
        ),
        const Locale('en', 'US'),
      );
      expect(
        KortexL10n.localeResolutionCallback(
          const Locale('es', 'MX'),
          KortexL10n.defaultSupportedLocales,
        ),
        const Locale('es', 'ES'),
      );
      expect(
        KortexL10n.localeResolutionCallback(
          const Locale('fr', 'FR'),
          KortexL10n.defaultSupportedLocales,
        ),
        const Locale('pt', 'BR'),
      );
      expect(
        KortexL10n.localeResolutionCallback(
          null,
          KortexL10n.defaultSupportedLocales,
        ),
        const Locale('pt', 'BR'),
      );
    });
  });

  group('KortexLocaleController', () {
    test('uses initialLocale when provided and notifies on change', () {
      final changed = <Locale>[];
      final controller = KortexLocaleController(
        initialLocale: const Locale('en', 'US'),
        onLocaleChanged: changed.add,
      );
      addTearDown(controller.dispose);

      expect(controller.value, const Locale('en', 'US'));

      controller.setLocale(const Locale('en', 'US'));
      expect(changed, isEmpty);

      controller.setLocale(const Locale('es', 'ES'));
      expect(controller.value, const Locale('es', 'ES'));
      expect(changed, <Locale>[const Locale('es', 'ES')]);
    });

    test('resetToSystemLocale falls back to supported or pt_BR', () {
      final controller = KortexLocaleController(
        initialLocale: const Locale('es', 'ES'),
      );
      addTearDown(controller.dispose);

      controller.resetToSystemLocale();
      expect(
        KortexL10n.defaultSupportedLocales.any(
          (l) => l.languageCode == controller.value.languageCode,
        ),
        isTrue,
      );
    });
  });

  group('Widgets, translations & KortexLocalizationScope', () {
    testWidgets(
      'renders pt, en, es translations with placeholders and runtime switch',
      (tester) async {
        final controller = KortexLocaleController(
          initialLocale: const Locale('pt', 'BR'),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          KortexLocalizationScope(
            controller: controller,
            child: ValueListenableBuilder<Locale>(
              valueListenable: controller,
              builder: (context, locale, _) {
                return MaterialApp(
                  locale: locale,
                  supportedLocales: KortexL10n.defaultSupportedLocales,
                  localizationsDelegates: KortexL10n.defaultDelegates,
                  localeResolutionCallback: KortexL10n.localeResolutionCallback,
                  home: Scaffold(
                    body: Builder(
                      builder: (context) {
                        final l10n = context.kortexL10n;
                        final scoped = KortexLocalizationScope.of(context);
                        return Column(
                          children: <Widget>[
                            Text(l10n.save),
                            Text(l10n.minLength(3)),
                            Text(l10n.maxLength(50)),
                            Text(l10n.passwordTooShort(8)),
                            Text(context.currentLocale.toLanguageTag()),
                            Text(scoped.value.languageCode),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Salvar'), findsOneWidget);
        expect(find.text('Deve ter pelo menos 3 caracteres.'), findsOneWidget);
        expect(find.text('Deve ter no máximo 50 caracteres.'), findsOneWidget);
        expect(
          find.text('A senha deve ter pelo menos 8 caracteres.'),
          findsOneWidget,
        );
        expect(find.text('pt-BR'), findsOneWidget);

        controller.setLocale(const Locale('en', 'US'));
        await tester.pumpAndSettle();

        expect(find.text('Save'), findsOneWidget);
        expect(find.text('Must be at least 3 characters.'), findsOneWidget);
        expect(find.text('Must be at most 50 characters.'), findsOneWidget);
        expect(
          find.text('Password must be at least 8 characters.'),
          findsOneWidget,
        );
        expect(find.text('en-US'), findsOneWidget);

        controller.setLocale(const Locale('es', 'ES'));
        await tester.pumpAndSettle();

        expect(find.text('Guardar'), findsOneWidget);
        expect(find.text('Debe tener al menos 3 caracteres.'), findsOneWidget);
        expect(
          find.text('Debe tener como máximo 50 caracteres.'),
          findsOneWidget,
        );
        expect(
          find.text('La contraseña debe tener al menos 8 caracteres.'),
          findsOneWidget,
        );
        expect(find.text('es-ES'), findsOneWidget);
      },
    );

    testWidgets(
      'supports readOf, context.localeController, and context.setLocale',
      (tester) async {
        final controller = KortexLocaleController(
          initialLocale: const Locale('pt', 'BR'),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          KortexLocalizationScope(
            controller: controller,
            child: ValueListenableBuilder<Locale>(
              valueListenable: controller,
              builder: (context, locale, _) {
                return MaterialApp(
                  locale: locale,
                  supportedLocales: KortexL10n.defaultSupportedLocales,
                  localizationsDelegates: KortexL10n.defaultDelegates,
                  localeResolutionCallback: KortexL10n.localeResolutionCallback,
                  home: Scaffold(
                    body: Builder(
                      builder: (context) {
                        final readController = KortexLocalizationScope.readOf(
                          context,
                        );
                        expect(readController, same(controller));
                        expect(context.localeController, same(controller));
                        return TextButton(
                          onPressed: () =>
                              context.setLocale(const Locale('en', 'US')),
                          child: Text(context.kortexL10n.save),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Salvar'), findsOneWidget);

        await tester.tap(find.byType(TextButton));
        await tester.pumpAndSettle();

        expect(controller.value, const Locale('en', 'US'));
        expect(find.text('Save'), findsOneWidget);
      },
    );
  });
}

class _DummyDelegate extends LocalizationsDelegate<String> {
  const _DummyDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<String> load(Locale locale) async => 'dummy';

  @override
  bool shouldReload(covariant LocalizationsDelegate<String> old) => false;
}
