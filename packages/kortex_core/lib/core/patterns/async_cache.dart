// Cache assíncrono com TTL: retorna o valor em cache enquanto o item não
// expira; [invalidate] descarta imediatamente.
//
// Atribuição: **idioma de cache com TTL (tooling)** — fora dos 23 GoF.

/// Cache assíncrono com TTL: [getOrLoad] retorna o valor em cache se o item
/// foi carregado dentro de [duration]; caso contrário executa [load] e
/// armazena. [invalidate] descarta o valor imediatamente.
///
/// Concurrency policy: there is no single-flight — each [getOrLoad] miss
/// starts its own [load], and the last load to conclude fills the cache
/// unless [invalidate] superseded it while it was in progress.
class AsyncCache<T> {
  AsyncCache({
    required this.duration,
    required this.load,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration duration;
  final Future<T> Function() load;
  final DateTime Function() _clock;

  T? _valor;
  DateTime? _gravadoEm;
  bool _sujo = true;
  var _generation = 0;

  /// Retorna o valor em cache quando dentro do TTL; caso contrário executa
  /// [load], armazena e devolve o valor novo. A load superseded by
  /// [invalidate] while in progress is returned to its caller but not stored.
  Future<T> getOrLoad() async {
    final gravadoEm = _gravadoEm;
    if (!_sujo &&
        gravadoEm != null &&
        _clock().difference(gravadoEm) < duration) {
      return _valor as T;
    }
    final generation = _generation;
    final novo = await load();
    _storeIfCurrent(generation, novo);
    return novo;
  }

  /// Descarta o valor em cache e força novo carregamento no próximo accesso.
  /// Also supersedes any load in progress: see [getOrLoad].
  void invalidate() {
    _valor = null;
    _gravadoEm = null;
    _sujo = true;
    _generation++;
  }

  void _storeIfCurrent(int generation, T value) {
    if (generation != _generation) return;
    _valor = value;
    _gravadoEm = _clock();
    _sujo = false;
  }
}
