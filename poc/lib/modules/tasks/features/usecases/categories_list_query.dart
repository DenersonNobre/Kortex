/// Query de listagem de categorias (`ListCategoriesQuery`).
///
/// SRP: consultar categorias ordenadas. NÃO faz: mutar estado.
/// Dependências: port do agregado (puro).
library;

import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

/// Query de listagem de categorias.
class CategoriesListQuery {
  /// Cria a query sobre [categories].
  const CategoriesListQuery(this._categories);

  final ICategoryRepository _categories;

  /// Lista todas ordenadas por `id`.
  List<Category> call() => _categories.findAll();
}
