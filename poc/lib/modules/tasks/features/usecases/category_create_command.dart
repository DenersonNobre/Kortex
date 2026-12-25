/// Mutação de criação de categoria (`CreateCategoryCommand`).
///
/// SRP: validar nome/cor via VOs e persistir. NÃO faz: vincular tasks.
/// Dependências: port de categorias (puro).
library;

import 'package:poc/core/core.dart';

import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

/// Cria categorias com VOs validados.
class CategoryCreateCommand {
  /// Cria o command sobre [categories].
  const CategoryCreateCommand(this._categories);

  final ICategoryRepository _categories;

  /// Valida e persiste, ou `Fail` do VO (nada persiste).
  AppResult<Category> call(String name, String color) {
    final draft = Category.draft(name, color);
    if (draft is Failure<Category, AppFailure>) {
      return draft;
    }
    return Success(
      _categories.save((draft as Success<Category, AppFailure>).value),
    );
  }
}
