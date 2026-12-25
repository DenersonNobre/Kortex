/// Cor hexadecimal validada (`CategoryColor`).
///
/// SRP: garantir o formato `#RRGGBB` na fronteira de criação.
/// NÃO faz: conversão para `Color` do Flutter (papel da presentation).
///
/// Patterns: Value Object com fábrica que devolve `IResult`.
/// Dependências: `shared/result.dart` + códigos (puro).
library;

import 'package:poc/core/core.dart';

import '../failures/category_failures.dart';

/// Cor sempre no formato `#RRGGBB` (construção só via `create`).
final class CategoryColor {
  const CategoryColor._(this.value);

  static final RegExp _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

  /// Valor normalizado no formato `#RRGGBB`.
  final String value;

  /// Valida [raw] e devolve `Ok` ou `Fail` com código estável.
  static AppResult<CategoryColor> create(String raw) {
    final trimmed = raw.trim();
    if (!_hex.hasMatch(trimmed)) {
      return const Failure(
        AppFailure(
          CategoryFailureCodes.invalidColor,
          'Cor deve ser hexadecimal #RRGGBB.',
        ),
      );
    }
    return Success(CategoryColor._(trimmed));
  }
}
