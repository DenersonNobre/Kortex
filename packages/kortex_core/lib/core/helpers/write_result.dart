/// Resultado unificado de operações de escrita (`update`/`delete`).
///
/// Permite que consumidores agnósticos de backend interpretem quantidade de
/// registros afetados sem `switch` por driver.
final class WriteResult {
  const WriteResult({required this.affectedCount, this.payload});

  /// Escrita sem registros afetados.
  const WriteResult.none() : affectedCount = 0, payload = null;

  final int affectedCount;
  final Object? payload;
}
