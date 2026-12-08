import 'dart:math';

/// Generates correlation IDs for HTTP requests and trace events.
abstract final class KortexRequestId {
  static const String headerName = 'X-Request-Id';
  static final Random _random = Random.secure();

  /// Generates a unique 16-character lowercase hexadecimal ID.
  static String generate() {
    return List<String>.generate(
      8,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}

/// Lightweight structured telemetry event with sanitized context.
class KortexTraceEvent {
  KortexTraceEvent({
    DateTime? ts,
    required this.event,
    this.requestId,
    this.durationMs,
    Map<String, Object?> context = const <String, Object?>{},
  }) : ts = (ts ?? DateTime.now()).toUtc(),
       context = _sanitizeContext(context);

  final DateTime ts;
  final String event;
  final String? requestId;
  final int? durationMs;
  final Map<String, Object?> context;

  // Chaves sensíveis são redigidas na construção do evento para impedir
  // vazamento acidental de credenciais em logs ou telemetria remota.
  static const Set<String> _sensitiveKeys = <String>{
    'password',
    'token',
    'authorization',
    'secret',
    'apikey',
    'api_key',
    'cookie',
  };

  static Map<String, Object?> _sanitizeContext(Map<String, Object?> raw) {
    if (raw.isEmpty) {
      return const <String, Object?>{};
    }
    final Map<String, Object?> sanitized = <String, Object?>{};
    for (final MapEntry<String, Object?> entry in raw.entries) {
      final String normalizedKey = entry.key.toLowerCase();
      if (_sensitiveKeys.contains(normalizedKey)) {
        sanitized[entry.key] = '[REDACTED]';
      } else {
        sanitized[entry.key] = _sanitizeValue(entry.value);
      }
    }
    // Retorna mapa imutável para garantir que o contexto sanitizado não seja
    // adulterado após a criação do evento.
    return Map<String, Object?>.unmodifiable(sanitized);
  }

  static Object? _sanitizeValue(Object? value) {
    if (value == null || value is num || value is bool || value is String) {
      return value;
    }
    if (value is Map<String, Object?>) {
      return _sanitizeContext(value);
    }
    if (value is Iterable<Object?>) {
      return value.map(_sanitizeValue).toList(growable: false);
    }
    return value.toString();
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'ts': ts.toIso8601String(),
      'event': event,
      if (requestId != null) 'requestId': requestId,
      if (durationMs != null) 'durationMs': durationMs,
      'context': context,
    };
  }
}
