// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'kortex_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class KortexLocalizationsEs extends KortexLocalizations {
  KortexLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Cerrar';

  @override
  String get retry => 'Reintentar';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Cargando...';

  @override
  String get emptyState => 'No se encontraron elementos.';

  @override
  String get genericError => 'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get networkError =>
      'Error de conexión. Verifica tu internet e inténtalo de nuevo.';

  @override
  String get requiredField => 'Este campo es obligatorio.';

  @override
  String get invalidEmail => 'Ingresa un correo electrónico válido.';

  @override
  String get invalidDate => 'Ingresa una fecha válida.';

  @override
  String get invalidDocument => 'Ingresa un documento válido.';

  @override
  String minLength(int min) {
    return 'Debe tener al menos $min caracteres.';
  }

  @override
  String maxLength(int max) {
    return 'Debe tener como máximo $max caracteres.';
  }

  @override
  String passwordTooShort(int min) {
    return 'La contraseña debe tener al menos $min caracteres.';
  }
}
