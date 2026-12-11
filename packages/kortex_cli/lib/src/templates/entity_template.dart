String entityTemplate(String entityPascal) =>
    '''
class $entityPascal {
  const $entityPascal({required this.id, required this.nome});

  final String id;
  final String nome;
}
''';
