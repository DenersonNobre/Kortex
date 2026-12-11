import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_l10n/kortex_l10n.dart';

void main() {
  test('delegate rejects unsupported locale', () {
    expect(
      KortexLocalizations.delegate.isSupported(const Locale('fr')),
      isFalse,
    );
  });

  testWidgets('KortexLocalizations.of falls back when delegate is missing', (
    tester,
  ) async {
    KortexLocalizations? resolved;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            resolved = KortexLocalizations.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(resolved, isNull);
  });
}
