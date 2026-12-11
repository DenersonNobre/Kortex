// [ResultGuard] converte exceções em `IResult<T, IFailure>` preservando causa
// e `StackTrace`.
//
// SRP: capturar throws e traduzi-los para falhas tipadas. NÃO conhece nenhum
// backend: tradução específica entra por `FailureMapper` injetado na borda.
//
// Dependências: nenhuma além do próprio core (puro).

import 'failures.dart';
import 'result.dart';

/// Traduz um erro capturado em [IFailure], ou devolve `null` quando não o
/// reconhece (o próximo mapper, ou o fallback, assume).
typedef FailureMapper = IFailure? Function(Object error, StackTrace stackTrace);

/// Causa original de uma falha: o erro capturado e o seu `StackTrace`.
///
/// Mappers de backend a usam como `details` para que nenhum guard descarte
/// `(error, stackTrace)`.
final class FailureCause {
  const FailureCause(this.error, this.stackTrace);

  final Object error;
  final StackTrace stackTrace;

  @override
  String toString() => error.toString();
}

/// Acesso à causa original preservada por mappers e por [ResultGuard].
extension IFailureOrigin on IFailure {
  /// `StackTrace` do throw de origem; `null` se a falha foi montada à mão.
  StackTrace? get stackTrace => switch (details) {
    FailureCause(:final stackTrace) => stackTrace,
    _ => null,
  };

  /// Erro original (desembrulhado de [FailureCause]) ou os próprios `details`.
  Object? get originalError => switch (details) {
    FailureCause(:final error) => error,
    final other => other,
  };
}

/// Guarda central: nenhum adapter descarta `(error, stackTrace)`.
abstract final class ResultGuard {
  /// Executa [action] e devolve `Success` ou uma [IFailure] tipada.
  ///
  /// Ordem de resolução do erro capturado:
  /// 1. já é [IFailure] → repassado intacto;
  /// 2. primeiro de [mappers] que devolver não nulo;
  /// 3. [UnexpectedFailure] (preserva `error` e `stackTrace`).
  static Future<IResult<T, IFailure>> run<T>(
    Future<T> Function() action, {
    Iterable<FailureMapper> mappers = const [],
    String? context,
  }) async {
    try {
      return Success(await action());
    } catch (error, stackTrace) {
      return Failure(_resolve(error, stackTrace, mappers, context));
    }
  }

  /// Versão síncrona de [run].
  static IResult<T, IFailure> runSync<T>(
    T Function() action, {
    Iterable<FailureMapper> mappers = const [],
    String? context,
  }) {
    try {
      return Success(action());
    } catch (error, stackTrace) {
      return Failure(_resolve(error, stackTrace, mappers, context));
    }
  }

  static IFailure _resolve(
    Object error,
    StackTrace stackTrace,
    Iterable<FailureMapper> mappers,
    String? context,
  ) {
    return _mapped(error, stackTrace, mappers) ??
        UnexpectedFailure(
          error: error,
          stackTrace: stackTrace,
          message: context == null ? null : '$context: $error',
        );
  }

  static IFailure? _mapped(
    Object error,
    StackTrace stackTrace,
    Iterable<FailureMapper> mappers,
  ) {
    if (error is IFailure) return error;
    for (final mapper in mappers) {
      final mapped = mapper(error, stackTrace);
      if (mapped != null) return mapped;
    }
    return null;
  }
}
