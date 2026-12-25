import 'package:flutter_test/flutter_test.dart';
import 'package:poc/app/app_bootstrap.dart';
import 'package:poc/app/routes/app_router.dart';

void main() {
  testWidgets('entrada do app abre a tela de visitas', (tester) async {
    // Exercita a composição real do app (bootstrap + seed de demonstração).
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(AppBootstrap.buildRoot(router: router));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Visitas técnicas'), findsOneWidget);
    expect(find.text('Manutencao preventiva servidor'), findsOneWidget);
  });
}
