import '../patterns/result.dart';
import '../patterns/result_guard.dart';

/// Posição composta `(updatedAt, id)` no stream de sincronização incremental.
final class SyncCursor {
  const SyncCursor({required this.updatedAt, required this.id});

  final DateTime updatedAt;
  final String id;
}

/// Porta de persistência de cursor de sincronização incremental.
abstract interface class ISyncCursorStore {
  Future<DateTime?> readCursor(String resource);

  Future<void> saveCursor(String resource, DateTime cursor);
}

/// Capacidade opcional de cursor composto `(updatedAt, id)` para evitar
/// reprocessamento de linhas com o mesmo timestamp.
abstract interface class ICompositeSyncCursorStore implements ISyncCursorStore {
  Future<SyncCursor?> readCompositeCursor(String resource);

  Future<void> saveCompositeCursor(String resource, SyncCursor cursor);
}

/// Implementação em memória de [ICompositeSyncCursorStore] para testes e
/// cenários efêmeros.
final class InMemorySyncCursorStore implements ICompositeSyncCursorStore {
  final Map<String, DateTime> _cursors = <String, DateTime>{};
  final Map<String, SyncCursor> _compositeCursors = <String, SyncCursor>{};

  @override
  Future<DateTime?> readCursor(String resource) async =>
      _compositeCursors[resource]?.updatedAt ?? _cursors[resource];

  @override
  Future<void> saveCursor(String resource, DateTime cursor) async {
    _cursors[resource] = cursor;
    _compositeCursors.remove(resource);
  }

  @override
  Future<SyncCursor?> readCompositeCursor(String resource) async =>
      _compositeCursors[resource];

  @override
  Future<void> saveCompositeCursor(String resource, SyncCursor cursor) async {
    _compositeCursors[resource] = cursor;
    _cursors[resource] = cursor.updatedAt;
  }
}

/// Relatório genérico de sincronização incremental.
final class SyncReport {
  const SyncReport({
    required this.resource,
    required this.pulledCount,
    required this.pushedCount,
    required this.newCursor,
  });

  final String resource;
  final int pulledCount;
  final int pushedCount;
  final DateTime newCursor;
}

/// Função de busca paginada usada por [KortexIncrementalSync.pull].
typedef SyncFetchPages = Future<IResult<int, IFailure>> Function({
  required String resource,
  required DateTime since,
  required String updatedAtField,
  required String idField,
  required int pageSize,
  required Future<void> Function(List<Map<String, dynamic>> rows) onPage,
});

/// Função de upsert por linha usada por [KortexIncrementalSync.push].
typedef SyncUpsertRow = Future<IResult<Object?, IFailure>> Function({
  required String resource,
  required Map<String, dynamic> row,
});

/// Algoritmo genérico de sincronização incremental (pull/push) agnóstico de
/// backend, com cursor composto `(updatedAt, id)` e suporte a soft-delete.
final class KortexIncrementalSync {
  const KortexIncrementalSync({
    required this.cursorStore,
    required this.fetchPages,
    required this.upsertRow,
  });

  final ISyncCursorStore cursorStore;
  final SyncFetchPages fetchPages;
  final SyncUpsertRow upsertRow;

  Future<IResult<SyncReport, IFailure>> pull({
    required String resource,
    required Future<void> Function(List<Map<String, dynamic>> rows) onRows,
    DateTime? fallbackSince,
    String updatedAtField = 'updated_at',
    String idField = 'id',
    String? deletedAtField,
    int pageSize = 1000,
    List<FailureMapper> mappers = const [],
  }) {
    return ResultGuard.run(
      () async {
        final savedCursor = await cursorStore.readCursor(resource);
        final savedComposite = await _readCompositeCursor(resource);
        final since =
            savedComposite?.updatedAt ??
            savedCursor ??
            fallbackSince ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

        var pulledCount = 0;
        var sawRows = false;
        var highWatermark = savedComposite;

        final result = await fetchPages(
          resource: resource,
          since: since,
          updatedAtField: updatedAtField,
          idField: idField,
          pageSize: pageSize,
          onPage: (rows) async {
            sawRows = true;
            final activeRows = <Map<String, dynamic>>[];
            for (final row in rows) {
              final cursor = _cursorFromRow(row, updatedAtField, idField);
              final prev = highWatermark;
              if (prev != null && _compareCursors(cursor, prev) <= 0) {
                continue;
              }
              highWatermark = cursor;
              if (deletedAtField == null || row[deletedAtField] == null) {
                activeRows.add(row);
              }
            }
            if (activeRows.isNotEmpty) {
              await onRows(activeRows);
              pulledCount += activeRows.length;
            }
          },
        );

        switch (result) {
          case Failure(value: final failure):
            throw failure;
          case Success():
            final newCursor = highWatermark?.updatedAt ?? since;
            final watermark = highWatermark;
            if (sawRows && watermark != null) {
              await _saveCompositeCursor(resource, watermark);
            }
            return SyncReport(
              resource: resource,
              pulledCount: pulledCount,
              pushedCount: 0,
              newCursor: newCursor,
            );
        }
      },
      mappers: mappers,
      context: 'Sync [$resource]',
    );
  }

  Future<IResult<int, IFailure>> push({
    required String resource,
    required List<Map<String, dynamic>> pendingRows,
    List<FailureMapper> mappers = const [],
  }) {
    return ResultGuard.run(
      () async {
        for (final row in pendingRows) {
          final result = await upsertRow(resource: resource, row: row);
          if (result case Failure(value: final failure)) {
            throw failure;
          }
        }
        return pendingRows.length;
      },
      mappers: mappers,
      context: 'Sync [$resource]',
    );
  }

  Future<SyncCursor?> _readCompositeCursor(String resource) {
    final store = cursorStore;
    if (store is ICompositeSyncCursorStore) {
      return store.readCompositeCursor(resource);
    }
    return Future<SyncCursor?>.value();
  }

  Future<void> _saveCompositeCursor(String resource, SyncCursor cursor) {
    final store = cursorStore;
    if (store is ICompositeSyncCursorStore) {
      return store.saveCompositeCursor(resource, cursor);
    }
    return store.saveCursor(resource, cursor.updatedAt);
  }

  SyncCursor _cursorFromRow(
    Map<String, dynamic> row,
    String updatedAtField,
    String idField,
  ) {
    final rawUpdatedAt = row[updatedAtField];
    final parsed = switch (rawUpdatedAt) {
      DateTime value => value,
      String value => DateTime.tryParse(value),
      _ => null,
    };
    final rawId = row[idField];
    if (parsed == null || rawId == null) {
      throw FormatException(
        'Sync rows require valid $updatedAtField and $idField values',
      );
    }
    return SyncCursor(updatedAt: parsed.toUtc(), id: rawId.toString());
  }

  int _compareCursors(SyncCursor left, SyncCursor right) {
    final ts = left.updatedAt.compareTo(right.updatedAt);
    if (ts != 0) return ts;
    return left.id.compareTo(right.id);
  }
}
