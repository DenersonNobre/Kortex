/// Entrada do app de visitas tecnicas (POC do pacote `kortex`).
///
/// SRP: iniciar o app; toda a composicao vive em `app/app_bootstrap.dart`.
/// NAO faz: regra de negocio nem composicao de dependencias.
library;

import 'app/app_bootstrap.dart';

/// Ponto de entrada.
void main() => AppBootstrap.run();
