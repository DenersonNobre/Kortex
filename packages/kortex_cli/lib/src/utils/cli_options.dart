import 'cli_colors.dart';
import 'cli_command.dart';
import 'cli_errors.dart';
import 'cli_messages.dart';

/// Parsed global and scaffold options for a `kortex_cli` invocation.
class KortexCliOptions {
  const KortexCliOptions({
    required this.positional,
    this.force = false,
    this.dryRun = false,
    this.runFlutterCreate = true,
    this.runPubGet = true,
    this.wireModule = true,
    this.platforms,
    this.org,
  });

  final List<String> positional;
  final bool force;
  final bool dryRun;
  final bool runFlutterCreate;
  final bool runPubGet;
  final bool wireModule;
  final String? platforms;
  final String? org;
}

/// Parses CLI flags while preserving positional arguments in order.
KortexCliOptions parseKortexCliArgs(List<String> args) {
  var force = false;
  var dryRun = false;
  var runFlutterCreate = true;
  var runPubGet = true;
  var wireModule = true;
  String? platforms;
  String? org;
  final positional = <String>[];

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == kortexForceFlag) {
      force = true;
    } else if (arg == '--dry-run') {
      dryRun = true;
    } else if (arg == '--no-color') {
      KortexCliColors.noColorFlag = true;
    } else if (arg == '--no-flutter-create') {
      runFlutterCreate = false;
    } else if (arg == '--no-pub') {
      runPubGet = false;
    } else if (arg == '--no-wire') {
      wireModule = false;
    } else if (arg.startsWith('--platforms=')) {
      platforms = _requireValue(
        arg.substring('--platforms='.length),
        '--platforms',
      );
    } else if (arg == '--platforms') {
      platforms = _consumeNext(args, ++i, '--platforms');
    } else if (arg.startsWith('--org=')) {
      org = _requireValue(arg.substring('--org='.length), '--org');
    } else if (arg == '--org') {
      org = _consumeNext(args, ++i, '--org');
    } else if (arg == '--help' || arg == '--version') {
      positional.add(arg);
    } else if (arg.startsWith('--')) {
      throw KortexUsageError(KortexCliMessages.unknownOption(arg));
    } else {
      positional.add(arg);
    }
  }

  return KortexCliOptions(
    positional: positional,
    force: force,
    dryRun: dryRun,
    runFlutterCreate: runFlutterCreate,
    runPubGet: runPubGet,
    wireModule: wireModule,
    platforms: platforms,
    org: org,
  );
}

String _consumeNext(List<String> args, int index, String flag) {
  if (index >= args.length) {
    throw KortexUsageError(KortexCliMessages.missingValueForFlag(flag));
  }
  return _requireValue(args[index], flag);
}

String _requireValue(String value, String flag) {
  if (value.trim().isEmpty || value.startsWith('--')) {
    throw KortexUsageError(KortexCliMessages.missingValueForFlag(flag));
  }
  return value.trim();
}
