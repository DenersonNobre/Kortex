import 'dart:async';
import 'dart:io';

import 'package:kortex_cli/kortex_cli.dart';
import 'package:test/test.dart';

({int code, String out, String err}) _run(List<String> args) {
  final out = StringBuffer();
  final err = StringBuffer();
  final code = runZoned(
    () => runKortexCli(args, Directory.systemTemp),
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) => out.writeln(line),
    ),
  );
  // stdout/stderr writes from runKortexCli go to real stdio; capture exit code path only.
  return (code: code, out: out.toString(), err: err.toString());
}

void main() {
  group('version/help', () {
    test('--version returns 0', () {
      expect(_run(['--version']).code, 0);
    });

    test('-v returns 0', () {
      expect(_run(['-v']).code, 0);
    });

    test('help returns 0', () {
      expect(_run(['help']).code, 0);
    });

    test('--help returns 0', () {
      expect(_run(['--help']).code, 0);
    });

    for (final cmd in ['create', 'init', 'module', 'feature', 'page']) {
      test('help  returns 0', () {
        expect(_run(['help', cmd]).code, 0);
      });

      test(' --help returns 0', () {
        expect(_run([cmd, '--help']).code, 0);
      });

      test(' -h returns 0', () {
        expect(_run([cmd, '-h']).code, 0);
      });
    }

    test('help unknown command returns exit 64', () {
      expect(_run(['help', 'nope']).code, 64);
    });
  });
}
