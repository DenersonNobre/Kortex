// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'kortex_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class KortexLocalizationsPt extends KortexLocalizations {
  KortexLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get delete => 'Excluir';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Fechar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Carregando...';

  @override
  String get emptyState => 'Nenhum item encontrado.';

  @override
  String get genericError => 'Ocorreu um erro inesperado. Tente novamente.';

  @override
  String get networkError =>
      'Falha de conexão. Verifique sua internet e tente novamente.';

  @override
  String get requiredField => 'Este campo é obrigatório.';

  @override
  String get invalidEmail => 'Informe um e-mail válido.';

  @override
  String get invalidDate => 'Informe uma data válida.';

  @override
  String get invalidDocument => 'Informe um documento válido.';

  @override
  String minLength(int min) {
    return 'Deve ter pelo menos $min caracteres.';
  }

  @override
  String maxLength(int max) {
    return 'Deve ter no máximo $max caracteres.';
  }

  @override
  String passwordTooShort(int min) {
    return 'A senha deve ter pelo menos $min caracteres.';
  }
}
