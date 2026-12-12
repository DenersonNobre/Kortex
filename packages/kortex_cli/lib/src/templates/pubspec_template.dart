const String kortexLibVersionConstraint = '^0.1.3';
const String kortexLintVersionConstraint = '^0.1.2';

String pubspecTemplate(String appName) =>
    '''
name: $appName
description: A Kortex Flutter application.
publish_to: none
version: 1.0.0+1

environment:
  sdk: ^3.13.5

dependencies:
  flutter:
    sdk: flutter
  kortex_lib: $kortexLibVersionConstraint

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  kortex_lint: $kortexLintVersionConstraint

flutter:
  uses-material-design: true
''';

/// Injects `kortex_lib` into an existing `pubspec.yaml` when absent.
String ensureKortexDependencyInPubspec(String content) {
  if (RegExp(r'^\s*kortex_lib\s*:', multiLine: true).hasMatch(content)) {
    return content;
  }

  final lines = content.split('\n');
  final depsIndex = lines.indexWhere(
    (line) => RegExp(r'^dependencies:\s*$').hasMatch(line.trimRight()),
  );
  if (depsIndex == -1) {
    final suffix = content.endsWith('\n') ? '' : '\n';
    return '$content${suffix}dependencies:\n  kortex_lib: $kortexLibVersionConstraint\n';
  }

  var insertIndex = depsIndex + 1;
  while (insertIndex < lines.length) {
    final line = lines[insertIndex];
    final trimmed = line.trim();
    if (trimmed.isNotEmpty && !line.startsWith(' ') && !line.startsWith('\t')) {
      break;
    }
    insertIndex++;
  }

  lines.insert(insertIndex, '  kortex_lib: $kortexLibVersionConstraint');
  return lines.join('\n');
}
