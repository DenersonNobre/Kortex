/// Entrada do app de visitas tecnicas (POC do pacote `kortex`).
///
/// SRP: iniciar o app; toda a composicao vive em `app/app_module.dart`.
/// NAO faz: regra de negocio nem composicao de dependencias.
library;

import 'app/app_module.dart';

/// Ponto de entrada.
void main() => AppModule.run();
