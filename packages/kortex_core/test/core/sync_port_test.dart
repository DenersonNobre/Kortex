import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart';

void main() {
  group('KortexIncrementalSync', () {
    test(
      'pull advances composite cursor and filters soft-deleted rows',
      () async {
        final store = InMemorySyncCursorStore();
        final delivered = <Map<String, dynamic>>[];

        final sync = KortexIncrementalSync(
          cursorStore: store,
          fetchPages:
              ({
                required resource,
                required since,
                required updatedAtField,
                required idField,
                required pageSize,
                required onPage,
              }) async {
                await onPage([
                  {
                    'id': '1',
                    'updated_at': '2026-01-01T10:00:00.000Z',
                    'name': 'active',
                  },
                  {
                    'id': '2',
                    'updated_at': '2026-01-01T11:00:00.000Z',
                    'deleted_at': '2026-01-01T11:00:00.000Z',
                  },
                ]);
                return const Success(2);
              },
          upsertRow: ({required resource, required row}) async => Success(row),
        );

        final result = await sync.pull(
          resource: 'tasks',
          deletedAtField: 'deleted_at',
          onRows: (rows) async => delivered.addAll(rows),
        );

        final report = result.getOrNull()!;
        expect(report.pulledCount, 1);
        expect(delivered.map((r) => r['id']), ['1']);
        final saved = await store.readCompositeCursor('tasks');
        expect(saved?.id, '2');
        expect(saved?.updatedAt, DateTime.utc(2026, 1, 1, 11));
      },
    );

    test('push stops on first failure', () async {
      final sync = KortexIncrementalSync(
        cursorStore: InMemorySyncCursorStore(),
        fetchPages: ({
          required resource,
          required since,
          required updatedAtField,
          required idField,
          required pageSize,
          required onPage,
        }) async => const Success(0),
        upsertRow: ({required resource, required row}) async {
          if (row['id'] == '2') {
            return const Failure(ConflictFailure('dup'));
          }
          return Success(row);
        },
      );

      final result = await sync.push(
        resource: 'tasks',
        pendingRows: const [
          {'id': '1'},
          {'id': '2'},
        ],
      );

      expect(result.getOrNullFailure(), isA<ConflictFailure>());
    });

    test('pull converts raw exceptions from onRows into Failure', () async {
      final sync = KortexIncrementalSync(
        cursorStore: InMemorySyncCursorStore(),
        fetchPages:
            ({
              required resource,
              required since,
              required updatedAtField,
              required idField,
              required pageSize,
              required onPage,
            }) async {
              await onPage([
                {'id': '1', 'updated_at': '2026-01-01T10:00:00.000Z'},
              ]);
              return const Success(1);
            },
        upsertRow: ({required resource, required row}) async => Success(row),
      );

      final result = await sync.pull(
        resource: 'tasks',
        onRows: (_) async => throw StateError('db write failed'),
      );

      expect(result.getOrNullFailure(), isA<UnexpectedFailure>());
    });
  });
}
