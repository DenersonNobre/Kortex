/// Brazilian federative units (UF) with IBGE codes and regions.
enum UfBr {
  ac('AC', 'Acre', 12, 'Norte'),
  al('AL', 'Alagoas', 27, 'Nordeste'),
  ap('AP', 'Amapá', 16, 'Norte'),
  am('AM', 'Amazonas', 13, 'Norte'),
  ba('BA', 'Bahia', 29, 'Nordeste'),
  ce('CE', 'Ceará', 23, 'Nordeste'),
  df('DF', 'Distrito Federal', 53, 'Centro-Oeste'),
  es('ES', 'Espírito Santo', 32, 'Sudeste'),
  go('GO', 'Goiás', 52, 'Centro-Oeste'),
  ma('MA', 'Maranhão', 21, 'Nordeste'),
  mt('MT', 'Mato Grosso', 51, 'Centro-Oeste'),
  ms('MS', 'Mato Grosso do Sul', 50, 'Centro-Oeste'),
  mg('MG', 'Minas Gerais', 31, 'Sudeste'),
  pa('PA', 'Pará', 15, 'Norte'),
  pb('PB', 'Paraíba', 25, 'Nordeste'),
  pr('PR', 'Paraná', 41, 'Sul'),
  pe('PE', 'Pernambuco', 26, 'Nordeste'),
  pi('PI', 'Piauí', 22, 'Nordeste'),
  rj('RJ', 'Rio de Janeiro', 33, 'Sudeste'),
  rn('RN', 'Rio Grande do Norte', 24, 'Nordeste'),
  rs('RS', 'Rio Grande do Sul', 43, 'Sul'),
  ro('RO', 'Rondônia', 11, 'Norte'),
  rr('RR', 'Roraima', 14, 'Norte'),
  sc('SC', 'Santa Catarina', 42, 'Sul'),
  sp('SP', 'São Paulo', 35, 'Sudeste'),
  se('SE', 'Sergipe', 28, 'Nordeste'),
  to('TO', 'Tocantins', 17, 'Norte');

  const UfBr(this.code, this.name, this.ibgeCode, this.region);

  /// Two-letter uppercase abbreviation (e.g. `'SP'`).
  final String code;

  /// Full Portuguese name (e.g. `'São Paulo'`).
  final String name;

  /// Two-digit IBGE code (e.g. `35`).
  final int ibgeCode;

  /// Geographic macro-region (e.g. `'Sudeste'`).
  final String region;

  /// Parses [value] by two-letter [code] (case-insensitive) or [ibgeCode].
  static UfBr? tryParse(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    final upper = trimmed.toUpperCase();
    for (final uf in values) {
      if (uf.code == upper) return uf;
    }

    final parsedCode = int.tryParse(trimmed);
    if (parsedCode == null) return null;
    for (final uf in values) {
      if (uf.ibgeCode == parsedCode) return uf;
    }

    return null;
  }
}
