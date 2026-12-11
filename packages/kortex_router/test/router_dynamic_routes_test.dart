import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kortex_router/kortex_router.dart';

void main() {
  testWidgets(
    'KortexRouter supports pathParameters, named routes and nested routes',
    (tester) async {
      final router = KortexRouter(
        initialLocation: '/',
        routes: [
          KortexRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => TextButton(
              onPressed: () => context.goNamed(
                'item-detail',
                pathParameters: const {'id': '42'},
              ),
              child: const Text('go-detail'),
            ),
            routes: [
              KortexRoute(
                path: 'items/:id',
                name: 'item-detail',
                builder: (context, state) =>
                    Text('item:${state.pathParameters['id']}'),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(routerConfig: router.goRouter),
      );
      expect(find.text('go-detail'), findsOneWidget);

      await tester.tap(find.text('go-detail'));
      await tester.pumpAndSettle();
      expect(find.text('item:42'), findsOneWidget);
    },
  );
}
