import 'dart:async';

import 'package:kortex_core/core/core.dart';
import 'package:test/test.dart';

void main() {
  group('AsyncCache (TTL)', () {
    test('dentro do TTL usa cache sem recarregar', () async {
      var agora = DateTime(2026, 1, 1);
      var chamadas = 0;
      final cache = AsyncCache<String>(
        duration: const Duration(minutes: 5),
        load: () async {
          chamadas++;
          return 'valor-$chamadas';
        },
        clock: () => agora,
      );

      expect(await cache.getOrLoad(), 'valor-1');
      agora = agora.add(const Duration(minutes: 1));
      expect(await cache.getOrLoad(), 'valor-1');
      expect(chamadas, 1);
    });

    test('expirado no TTL recarrega', () async {
      var agora = DateTime(2026, 1, 1);
      var chamadas = 0;
      final cache = AsyncCache<String>(
        duration: const Duration(minutes: 5),
        load: () async {
          chamadas++;
          return 'valor-$chamadas';
        },
        clock: () => agora,
      );

      await cache.getOrLoad();
      agora = agora.add(const Duration(minutes: 5));
      expect(await cache.getOrLoad(), 'valor-2');
      expect(chamadas, 2);
    });

    test('invalidate() força recarga imediata', () async {
      var chamadas = 0;
      final cache = AsyncCache<String>(
        duration: const Duration(minutes: 5),
        load: () async {
          chamadas++;
          return 'valor-$chamadas';
        },
      );

      await cache.getOrLoad();
      cache.invalidate();
      expect(await cache.getOrLoad(), 'valor-2');
      expect(chamadas, 2);
    });
  });

  group('AsyncCache (invalidação de carga em andamento)', () {
    test('carga concluída após invalidate() não repõe o cache', () async {
      final gates = <Completer<String>>[];
      final cache = _cacheWithGates(gates);

      final stale = cache.getOrLoad();
      cache.invalidate();
      gates[0].complete('valor-1');
      expect(await stale, 'valor-1');

      final fresh = cache.getOrLoad();
      expect(gates, hasLength(2), reason: 'the next access must reload');
      gates[1].complete('valor-2');
      expect(await fresh, 'valor-2');

      expect(await cache.getOrLoad(), 'valor-2');
      expect(gates, hasLength(2));
    });

    test(
      'carga antiga que conclui por último não sobrescreve a carga nova',
      () async {
        final gates = <Completer<String>>[];
        final cache = _cacheWithGates(gates);

        final stale = cache.getOrLoad();
        cache.invalidate();
        final fresh = cache.getOrLoad();
        gates[1].complete('valor-2');
        expect(await fresh, 'valor-2');

        gates[0].complete('valor-1');
        expect(await stale, 'valor-1');

        expect(await cache.getOrLoad(), 'valor-2');
        expect(gates, hasLength(2));
      },
    );

    test(
      'carga superada devolve ao chamador o próprio valor, sem exceção',
      () async {
        final gates = <Completer<String>>[];
        final cache = _cacheWithGates(gates);

        final stale = cache.getOrLoad();
        cache.invalidate();
        gates[0].complete('valor-1');

        expect(await stale, 'valor-1');
      },
    );

    test('chamadas concorrentes disparam cargas independentes '
        'e a última a concluir preenche o cache', () async {
      final gates = <Completer<String>>[];
      final cache = _cacheWithGates(gates);

      final first = cache.getOrLoad();
      final second = cache.getOrLoad();
      expect(gates, hasLength(2), reason: 'loads are not single-flight');

      gates[1].complete('valor-da-segunda');
      expect(await second, 'valor-da-segunda');
      gates[0].complete('valor-da-primeira');
      expect(await first, 'valor-da-primeira');

      expect(await cache.getOrLoad(), 'valor-da-primeira');
      expect(gates, hasLength(2));
    });

    test(
      'falha na carga não armazena valor e o próximo acesso tenta de novo',
      () async {
        final gates = <Completer<String>>[];
        final cache = _cacheWithGates(gates);

        final failed = cache.getOrLoad();
        final check = expectLater(failed, throwsStateError);
        gates[0].completeError(StateError('boom'));
        await check;

        final retry = cache.getOrLoad();
        expect(gates, hasLength(2), reason: 'the next access must retry');
        gates[1].complete('valor-2');
        expect(await retry, 'valor-2');
      },
    );

    test('falha de carga superada não afeta o valor novo em cache', () async {
      final gates = <Completer<String>>[];
      final cache = _cacheWithGates(gates);

      final stale = cache.getOrLoad();
      cache.invalidate();
      final fresh = cache.getOrLoad();
      gates[1].complete('valor-2');
      expect(await fresh, 'valor-2');

      final check = expectLater(stale, throwsStateError);
      gates[0].completeError(StateError('boom'));
      await check;

      expect(await cache.getOrLoad(), 'valor-2');
      expect(gates, hasLength(2));
    });
  });
}

/// Creates a 5-minute cache whose n-th load stays pending until the test
/// completes `gates[n]`.
AsyncCache<String> _cacheWithGates(List<Completer<String>> gates) {
  return AsyncCache<String>(
    duration: const Duration(minutes: 5),
    load: () {
      final gate = Completer<String>();
      gates.add(gate);
      return gate.future;
    },
  );
}
