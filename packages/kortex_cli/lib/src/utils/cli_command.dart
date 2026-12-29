import 'dart:io';

import 'cli_options.dart';

/// Contrato de comando do `kortex_cli` (OCP / ISP).
abstract class IKortexCliCommand {
  String get name;
  String get usage;
  int execute(
    List<String> args,
    Directory workingDirectory, {
    bool force = false,
    KortexCliOptions? options,
  });

  /// Prints detailed help for this command (options and examples).
  void printHelp();
}

/// Flag que autoriza sobrescrever arquivos gerados existentes.
const String kortexForceFlag = '--force';
