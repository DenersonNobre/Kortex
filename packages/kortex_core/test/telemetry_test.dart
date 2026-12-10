import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/core/core.dart';

void main() {
  group('KortexRequestId', () {
    test('headerName is X-Request-Id', () {
      expect(KortexRequestId.headerName, 'X-Request-Id');
    });

    test('generate returns 16-char lowercase hex string', () {
      final id = KortexRequestId.generate();
      expect(id, matches(RegExp(r'^[0-9a-f]{16}$')));
    });

    test('generate produces distinct IDs across calls', () {
      final ids = List<String>.generate(20, (_) => KortexRequestId.generate());
      expect(ids.toSet().length, 20);
    });
  });

  group('KortexTraceEvent', () {
    test(
      'redacts sensitive keys case-insensitively and in nested maps/lists',
      () {
        final event = KortexTraceEvent(
          event: 'auth.login',
          requestId: 'req-123',
          durationMs: 42,
          context: <String, Object?>{
            'username': 'alice',
            'password': 'secret-password',
            'Token': 'jwt-token',
            'AUTHORIZATION': 'Bearer abc',
            'api_key': 'key-123',
            'apiKey': 'key-456',
            'cookie': 'session=xyz',
            'nested': <String, Object?>{
              'secret': 'top-secret',
              'role': 'admin',
            },
            'items': <Object?>[
              <String, Object?>{'token': 'inner-token', 'ok': true},
            ],
          },
        );

        expect(event.context['username'], 'alice');
        expect(event.context['password'], '[REDACTED]');
        expect(event.context['Token'], '[REDACTED]');
        expect(event.context['AUTHORIZATION'], '[REDACTED]');
        expect(event.context['api_key'], '[REDACTED]');
        expect(event.context['apiKey'], '[REDACTED]');
        expect(event.context['cookie'], '[REDACTED]');

        final nested = event.context['nested']! as Map<String, Object?>;
        expect(nested['secret'], '[REDACTED]');
        expect(nested['role'], 'admin');

        final items = event.context['items']! as List<Object?>;
        final firstItem = items.first! as Map<String, Object?>;
        expect(firstItem['token'], '[REDACTED]');
        expect(firstItem['ok'], isTrue);
      },
    );

    test('context map is unmodifiable', () {
      final event = KortexTraceEvent(
        event: 'test.event',
        context: <String, Object?>{'k': 'v'},
      );

      expect(() => event.context['k'] = 'tampered', throwsUnsupportedError);
    });

    test('toJson serializes UTC timestamp and optional fields', () {
      final ts = DateTime.utc(2026, 12, 8, 20, 0, 0);
      final event = KortexTraceEvent(
        ts: ts,
        event: 'http.request',
        requestId: 'abcd1234abcd1234',
        durationMs: 15,
        context: <String, Object?>{'status': 200},
      );

      expect(event.toJson(), <String, Object?>{
        'ts': '2026-12-08T20:00:00.000Z',
        'event': 'http.request',
        'requestId': 'abcd1234abcd1234',
        'durationMs': 15,
        'context': <String, Object?>{'status': 200},
      });
    });
  });
}
