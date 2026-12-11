String toPascalCase(String input) => input
    .split(RegExp(r'[_\-\s]+'))
    .where((part) => part.isNotEmpty)
    .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
    .join();

/// Naive singularization for scaffold naming (`clientes` -> `cliente`).
String toEntityName(String moduleName) {
  if (moduleName.endsWith('s') && moduleName.length > 1) {
    return moduleName.substring(0, moduleName.length - 1);
  }
  return moduleName;
}

/// Normalizes a folder/app name into a safe package-like identifier.
String normalizePackageName(String input) {
  final normalized = input
      .trim()
      .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '')
      .toLowerCase();
  return normalized.isEmpty ? 'app' : normalized;
}
