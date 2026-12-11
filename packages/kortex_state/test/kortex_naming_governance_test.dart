import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all public abstract/sealed classes in kortex_state start with I', () {
    const widgetBaseExceptions = {'KortexWidget', 'KortexPage'};
    final libDir = Directory('lib/src');
    final violations = <String>[];
    final pattern = RegExp(
      r'^(?:abstract\s+(?:interface\s+|base\s+)?class|sealed\s+class)\s+([A-Za-z_]\w*)',
      multiLine: true,
    );

    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final content = entity.readAsStringSync();
      for (final match in pattern.allMatches(content)) {
        final name = match.group(1)!;
        if (name.startsWith('_') || widgetBaseExceptions.contains(name)) {
          continue;
        }
        if (!name.startsWith('I')) {
          violations.add('${entity.path}: $name');
        }
      }
    }

    expect(violations, isEmpty);
  });
}
