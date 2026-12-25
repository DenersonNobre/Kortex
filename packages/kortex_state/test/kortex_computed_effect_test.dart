import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_state/src/reactive/reactive.dart';

/// Observador de teste que conta notificações (zera após assinar).
class _Probe implements IKortexObserver {
  var reads = 0;

  @override
  void onRead(IKortexReactiveNode node) => reads++;
}

class _DisposeOnSecondReadProbe extends _Probe {
  _DisposeOnSecondReadProbe(this._onSecondRead);

  final void Function() _onSecondRead;

  @override
  void onRead(IKortexReactiveNode node) {
    super.onRead(node);
    if (reads == 2) _onSecondRead();
  }
}

class _ThrowingProbe implements IKortexObserver {
  _ThrowingProbe(this.error);

  final Object error;

  @override
  void onRead(IKortexReactiveNode node) => throw error;
}

class _CallbackObserver implements IKortexObserver {
  _CallbackObserver(this._callback);

  final void Function(IKortexReactiveNode node) _callback;

  @override
  void onRead(IKortexReactiveNode node) => _callback(node);
}

class _CountingSignal<T> extends KortexSignal<T> {
  _CountingSignal(super.initialValue);

  var observerAdds = 0;
  var observerRemovals = 0;

  @override
  void addObserver(IKortexObserver observer) {
    observerAdds++;
    super.addObserver(observer);
  }

  @override
  void removeObserver(IKortexObserver observer) {
    observerRemovals++;
    super.removeObserver(observer);
  }
}

class _ThrowingRemovalSignal<T> extends _CountingSignal<T> {
  _ThrowingRemovalSignal(super.initialValue);

  var throwOnRemove = false;

  @override
  void removeObserver(IKortexObserver observer) {
    super.removeObserver(observer);
    if (throwOnRemove) throw StateError('dependency cleanup failed');
  }
}

void main() {
  group('KortexComputed', () {
    test('é lazy: sem leitor, marca dirty sem recomputar até ler', () {
      final source = KortexSignal(1);
      var runs = 0;
      final doubled = KortexComputed(() {
        runs++;
        return source.value * 2;
      });

      expect(runs, 0);

      source.value = 2;
      expect(runs, 0);

      expect(doubled.value, 4);
      expect(runs, 1);
    });

    test('usa cache entre leituras sem mudança', () {
      final source = KortexSignal(1);
      var runs = 0;
      final doubled = KortexComputed(() {
        runs++;
        return source.value * 2;
      });

      expect(doubled.value, 2);
      expect(doubled.value, 2);
      expect(runs, 1);
    });

    test('invalida sem recomputar e mantém o cache quando equals aprova', () {
      final source = KortexSignal(5);
      var runs = 0;
      final tens = KortexComputed(() {
        runs++;
        return source.value ~/ 10;
      });
      final probe = _Probe();
      KortexTracker.runWithObserver(probe, () => tens.value);
      probe.reads = 0;

      source.value = 9;
      expect(probe.reads, 1);
      expect(runs, 1);
      expect(tens.value, 0);
      expect(runs, 2);

      source.value = 15;
      expect(probe.reads, 2);
      expect(runs, 2);
      expect(tens.value, 1);
      expect(runs, 3);
    });

    test(
      'desinscreve da fonte quando perde o último observer e atualiza ao reler',
      () {
        final source = _CountingSignal(1);
        var runs = 0;
        final computed = KortexComputed(() {
          runs++;
          return source.value * 2;
        });
        final effect = KortexEffect((_) {
          computed.value;
        });

        expect(runs, 1);
        expect(source.observerAdds, 1);

        effect.dispose();
        expect(source.observerRemovals, 1);

        source.value = 2;
        expect(runs, 1);

        expect(computed.value, 4);
        expect(runs, 2);
      },
    );

    test('1000 computeds não recomputam após descarte dos observers', () {
      final source = _CountingSignal(1);
      final counts = List<int>.filled(1000, 0);
      final computeds = List.generate(
        counts.length,
        (index) => KortexComputed(() {
          counts[index]++;
          return source.value * 2;
        }),
      );
      final effects = computeds
          .map((computed) => KortexEffect((_) => computed.value))
          .toList();

      for (final effect in effects) {
        effect.dispose();
      }

      expect(counts, everyElement(1));
      expect(source.observerAdds, 1000);
      expect(source.observerRemovals, 1000);

      source.value = 2;
      expect(counts, everyElement(1));

      expect(computeds.first.value, 4);
      expect(counts.first, 2);
      expect(counts.skip(1), everyElement(1));
    });

    test('preserva o snapshot de observers se o computed for descartado ao notificar', () {
      final source = KortexSignal(1);
      final doubled = KortexComputed(() => source.value * 2);
      late final _DisposeOnSecondReadProbe first;
      first = _DisposeOnSecondReadProbe(doubled.dispose);
      final second = _Probe();

      KortexTracker.runWithObserver(first, () => doubled.value);
      KortexTracker.runWithObserver(second, () => doubled.value);
      second.reads = 0;

      source.value = 2;

      expect(doubled.isDisposed, isTrue);
      expect(first.reads, 2);
      expect(second.reads, 1);
    });

    test('dispatch imediato notifica os demais observers após uma falha', () {
      final source = KortexSignal(1);
      final failure = StateError('observer failure');
      final second = _Probe();
      source.addObserver(_ThrowingProbe(failure));
      source.addObserver(second);

      expect(() => source.value = 2, throwsA(same(failure)));
      expect(second.reads, 1);
    });

    test('flush de batch notifica os demais observers após uma falha', () {
      final source = KortexSignal(1);
      final failure = StateError('observer failure');
      final second = _Probe();
      source.addObserver(_ThrowingProbe(failure));
      source.addObserver(second);

      expect(() => kortexBatch(() => source.value = 2), throwsA(same(failure)));
      expect(second.reads, 1);
    });

    test('batch entrega o fan-out completo com mais de 100 observers', () {
      final source = KortexSignal(1);
      final observers = List.generate(101, (_) => _Probe());
      for (final observer in observers) {
        source.addObserver(observer);
      }

      expect(() => kortexBatch(() => source.value = 2), returnsNormally);
      expect(observers.every((observer) => observer.reads == 1), isTrue);
    });

    test('agrega explicitamente falhas de múltiplos observers', () {
      final source = KortexSignal(1);
      final firstFailure = StateError('first observer failure');
      final secondFailure = StateError('second observer failure');
      final third = _Probe();
      source
        ..addObserver(_ThrowingProbe(firstFailure))
        ..addObserver(_ThrowingProbe(secondFailure))
        ..addObserver(third);

      Object? thrown;
      try {
        source.value = 2;
      } catch (error) {
        thrown = error;
      }

      expect(thrown, isNot(same(firstFailure)));
      expect(thrown, isNot(same(secondFailure)));
      final failures = (thrown as KortexObserverDispatchError).failures;
      expect(failures, hasLength(2));
      expect(
        failures.map((failure) => failure.error),
        containsAll([firstFailure, secondFailure]),
      );
      expect(
        failures.every((failure) => failure.stackTrace.toString().isNotEmpty),
        isTrue,
      );
      expect(third.reads, 1);
    });

    test('registra uma unica dependencia quando a computacao le o sinal repetidamente', () {
      final source = KortexSignal(1);
      var runs = 0;
      final sum = KortexComputed(() {
        runs++;
        return source.value + source.value;
      });
      final probe = _Probe();

      KortexTracker.runWithObserver(probe, () => sum.value);
      probe.reads = 0;

      source.value = 2;

      expect(probe.reads, 1);
      expect(runs, 1);
      expect(sum.value, 4);
      expect(runs, 2);
    });

    test(
      'propaga falha mid-chain sem devolver cache obsoleto e tenta novamente',
      () {
        final source = _CountingSignal(1);
        var attempts = 0;
        final inner = KortexComputed(() {
          attempts++;
          final value = source.value;
          if (value == 2) throw StateError('mid-chain failure');
          return value;
        });
        final outer = KortexComputed(() => inner.value * 2);

        expect(outer.value, 2);

        expect(() => source.value = 2, returnsNormally);
        expect(
          () => outer.value,
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'mid-chain failure',
            ),
          ),
        );
        expect(source.observerRemovals, 2);

        source.value = 3;
        expect(attempts, 2);
        expect(outer.value, 6);
        expect(attempts, 3);
      },
    );

    test('detecta ciclo direto com StateError descritivo e permite retry', () {
      var hasCycle = true;
      var attempts = 0;
      late KortexComputed<int> computed;
      computed = KortexComputed(() {
        attempts++;
        if (attempts > 2) throw StateError('recursive evaluation limit');
        return hasCycle ? computed.value : 42;
      });

      expect(
        () => computed.value,
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('Circular dependency'),
          ),
        ),
      );
      expect(attempts, 1);

      hasCycle = false;
      expect(computed.value, 42);
      expect(attempts, 2);
    });

    test(
      'detecta ciclo indireto com StateError descritivo e permite retry',
      () {
        var hasCycle = true;
        var attempts = 0;
        late KortexComputed<int> first;
        late KortexComputed<int> second;
        first = KortexComputed(() {
          attempts++;
          if (attempts > 2) throw StateError('recursive evaluation limit');
          return hasCycle ? second.value : 42;
        });
        second = KortexComputed(() => first.value + 1);

        expect(
          () => first.value,
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('Circular dependency'),
            ),
          ),
        );
        expect(attempts, 1);

        hasCycle = false;
        expect(first.value, 42);
        expect(attempts, 2);
      },
    );

    test('preserva a falha original ao invalidar dependente observado', () {
      final source = KortexSignal(1);
      final inner = KortexComputed(() {
        final value = source.value;
        if (value == 2) throw StateError('mid-chain failure');
        return value;
      });
      final outer = KortexComputed(() => inner.value * 2);
      final probe = _Probe();

      KortexTracker.runWithObserver(probe, () => outer.value);
      probe.reads = 0;

      expect(() => source.value = 2, returnsNormally);
      expect(probe.reads, 1);
      expect(
        () => outer.value,
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'mid-chain failure',
          ),
        ),
      );
    });

    test('preserva falha do compute e falha do observer com seus stacks', () {
      final source = KortexSignal(1);
      final computeFailure = StateError('compute failure');
      final observerFailure = StateError('observer failure');
      var shouldFail = false;
      final computed = KortexComputed(() {
        final value = source.value;
        if (shouldFail) throw computeFailure;
        return value;
      });
      final observer = _ThrowingProbe(observerFailure);
      computed.addObserver(observer);
      expect(computed.value, 1);
      shouldFail = true;

      expect(() => source.value = 2, throwsA(same(observerFailure)));
      expect(
        () => computed.value,
        throwsA(
          isA<KortexComputedNotificationError>()
              .having(
                (error) => error.computeError,
                'computeError',
                same(computeFailure),
              )
              .having(
                (error) => error.notificationError,
                'notificationError',
                same(observerFailure),
              ),
        ),
      );
    });

    test('preserva compute e observer no dispatch da invalidação', () {
      final source = KortexSignal(1);
      final computeFailure = StateError('compute failure');
      final observerFailure = StateError('observer failure');
      final computed = KortexComputed(() {
        final value = source.value;
        if (value == 2) throw computeFailure;
        return value;
      });
      computed.addObserver(_ThrowingProbe(observerFailure));
      expect(computed.value, 1);

      expect(() => source.value = 2, throwsA(same(observerFailure)));
      expect(
        () => computed.value,
        throwsA(
          isA<KortexComputedNotificationError>()
              .having(
                (error) => error.computeError,
                'computeError',
                same(computeFailure),
              )
              .having(
                (error) => error.notificationError,
                'notificationError',
                same(observerFailure),
              ),
        ),
      );
    });

    test('invalidação em cascata recalcula uma vez por leitura', () {
      final source = KortexSignal(1);
      var runs1 = 0;
      var runs2 = 0;
      final step1 = KortexComputed(() {
        runs1++;
        return source.value * 2;
      });
      final step2 = KortexComputed(() {
        runs2++;
        return step1.value + 1;
      });

      expect(step2.value, 3);

      source.value = 2;
      expect(step2.value, 5);
      expect(runs1, 2);
      expect(runs2, 2);
    });

    test('peek computa sem assinar o leitor', () {
      final source = KortexSignal(1);
      final probe = _Probe();
      final doubled = KortexComputed(() => source.value * 2);
      KortexTracker.runWithObserver(probe, () => doubled.peek());
      probe.reads = 0;

      source.value = 2;

      expect(probe.reads, 0);
      expect(doubled.peek(), 4);
    });

    test('leitura após dispose lança StateError', () {
      final doubled = KortexComputed(() => 1)..dispose();

      expect(doubled.isDisposed, isTrue);
      expect(() => doubled.value, throwsStateError);
      expect(() => doubled.peek(), throwsStateError);
    });
  });

  group('KortexEffect', () {
    test('executa na criação e reexecuta na mudança', () {
      final source = KortexSignal(1);
      var runs = 0;
      KortexEffect((_) {
        source.value;
        runs++;
      });

      expect(runs, 1);

      source.value = 2;
      expect(runs, 2);
    });

    for (final batched in [false, true]) {
      test(
        'diamante ${batched ? 'em' : 'fora de'} batch executa uma vez com valores finais',
        () {
          final source = KortexSignal(1);
          final left = KortexComputed(() => source.value * 2);
          final right = KortexComputed(() => source.value * 3);
          final observed = <(int, int)>[];
          final effect = KortexEffect((_) {
            observed.add((left.value, right.value));
          });
          addTearDown(effect.dispose);

          if (batched) {
            kortexBatch(() => source.value = 2);
          } else {
            source.value = 2;
          }

          expect(observed, [(2, 3), (4, 6)]);
        },
      );
    }

    test('effect deduplica invalidações recebidas pelos dois ramos', () {
      final source = KortexSignal(1);
      final left = KortexComputed(() => source.value * 2);
      final right = KortexComputed(() => source.value * 3);
      var runs = 0;
      var finalValues = (0, 0);
      final effect = KortexEffect((_) {
        runs++;
        finalValues = (left.value, right.value);
      });
      addTearDown(effect.dispose);

      source.value = 2;

      expect(runs, 2);
      expect(finalValues, (4, 6));
    });

    test('falha remove todas as dependencias coletadas na reexecucao', () {
      final trigger = _CountingSignal(1);
      final partial = _CountingSignal(1);
      final failure = StateError('effect failure');
      final failureStack = StackTrace.current;
      var shouldFail = false;
      var runs = 0;
      final effect = KortexEffect((_) {
        runs++;
        trigger.value;
        if (shouldFail) {
          partial.value;
          Error.throwWithStackTrace(failure, failureStack);
        }
      });
      addTearDown(effect.dispose);

      shouldFail = true;
      Object? observedError;
      StackTrace? observedStack;
      try {
        trigger.value = 2;
      } catch (error, stackTrace) {
        observedError = error;
        observedStack = stackTrace;
      }

      expect(observedError, same(failure));
      expect(observedStack?.toString(), failureStack.toString());
      expect(runs, 2);
      expect(trigger.observerRemovals, 2);
      expect(partial.observerRemovals, 1);

      expect(() => trigger.value = 3, returnsNormally);
      expect(() => partial.value = 2, returnsNormally);
      expect(runs, 2);
    });

    test('explicita falha do effect e falhas secundarias de cleanup', () {
      final trigger = KortexSignal(1);
      final partial = _ThrowingRemovalSignal(1);
      final trailing = _CountingSignal(1);
      final failure = StateError('effect failure');
      var shouldFail = false;
      final effect = KortexEffect((_) {
        trigger.value;
        if (shouldFail) {
          partial.value;
          trailing.value;
          partial.throwOnRemove = true;
          throw failure;
        }
      });
      addTearDown(effect.dispose);

      shouldFail = true;
      Object? observedError;
      try {
        trigger.value = 2;
      } catch (error) {
        observedError = error;
      }

      expect(observedError, isA<KortexEffectExecutionError>());
      final executionError = observedError! as KortexEffectExecutionError;
      expect(executionError.effectError, same(failure));
      expect(executionError.effectStackTrace.toString(), isNotEmpty);
      expect(executionError.cleanupFailures, hasLength(1));
      expect(
        executionError.cleanupFailures.single.error,
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'dependency cleanup failed',
        ),
      );
      expect(
        executionError.cleanupFailures.single.stackTrace.toString(),
        isNotEmpty,
      );
      expect(trailing.observerRemovals, 1);
    });

    test('executa onCleanup anterior antes de reexecutar', () {
      final source = KortexSignal(1);
      final log = <String>[];
      KortexEffect((onCleanup) {
        source.value;
        log.add('run');
        onCleanup(() => log.add('cleanup'));
      });

      source.value = 2;

      expect(log, ['run', 'cleanup', 'run']);
    });

    test(
      'autoescrita síncrona do próprio sinal converge até o valor final',
      () {
        final counter = KortexSignal(0);
        final effect = KortexEffect((_) {
          if (counter.value < 3) counter.value = counter.value + 1;
        });
        addTearDown(effect.dispose);

        expect(counter.value, 3);
      },
    );

    test('limita ciclo síncrono e permite cleanup dos efeitos após falha', () {
      final left = KortexSignal(0);
      final right = KortexSignal(0);
      var armed = false;
      var cleanupCount = 0;
      final first = KortexEffect((onCleanup) {
        left.value;
        if (armed) right.value = right.value + 1;
        onCleanup(() => cleanupCount++);
      });
      final second = KortexEffect((onCleanup) {
        right.value;
        if (armed) left.value = left.value + 1;
        onCleanup(() => cleanupCount++);
      });

      try {
        armed = true;
        expect(
          () => left.value = 1,
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('reentrant notification limit'),
            ),
          ),
        );
      } finally {
        armed = false;
        first.dispose();
        second.dispose();
      }

      expect(cleanupCount, greaterThanOrEqualTo(2));
    });

    test('dispose executa cleanup e para de reagir', () {
      final source = KortexSignal(1);
      final log = <String>[];
      final effect = KortexEffect((onCleanup) {
        source.value;
        log.add('run');
        onCleanup(() => log.add('cleanup'));
      });

      effect.dispose();

      source.value = 2;

      expect(log, ['run', 'cleanup']);
    });

    test('dispose remove dependencias mesmo se cleanup lancar', () {
      final source = _CountingSignal(1);
      final effect = KortexEffect((onCleanup) {
        source.value;
        onCleanup(() => throw StateError('cleanup failed'));
      });

      expect(source.observerAdds, 1);
      expect(effect.dispose, throwsStateError);
      expect(source.observerRemovals, 1);
    });

    test('debounce consolida mudanças rápidas em 1 reexecução', () async {
      final source = KortexSignal(1);
      var runs = 0;
      KortexEffect((_) {
        source.value;
        runs++;
      }, debounce: const Duration(milliseconds: 20));

      source.value = 2;
      source.value = 3;
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(runs, 2);
    });

    test('dispose cancela debounce pendente', () async {
      final source = KortexSignal(1);
      var runs = 0;
      final effect = KortexEffect((_) {
        source.value;
        runs++;
      }, debounce: const Duration(milliseconds: 30));

      source.value = 2;
      effect.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(runs, 1);
    });

    test(
      'não cria timer de debounce se o effect foi descartado na fila',
      () async {
        final source = KortexSignal(1);
        var runs = 0;
        late final KortexEffect effect;
        effect = KortexEffect((_) {
          source.value;
          runs++;
        }, debounce: const Duration(milliseconds: 1));
        source.addObserver(_CallbackObserver((_) => effect.dispose()));

        var createdTimers = 0;
        try {
          runZoned(
            () => source.value = 2,
            zoneSpecification: ZoneSpecification(
              createTimer: (self, parent, zone, duration, callback) {
                createdTimers++;
                return parent.createTimer(zone, duration, callback);
              },
            ),
          );

          expect(createdTimers, 0);
        } finally {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }

        expect(runs, 1);
      },
    );
  });
}
