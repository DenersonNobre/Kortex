import 'dart:io';

/// Port for running external CLI processes such as `flutter` (DIP).
abstract class ICliProcessRunner {
  ProcessResult run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
  });
}

/// Default process runner backed by `dart:io` [Process.runSync].
class SystemCliProcessRunner implements ICliProcessRunner {
  const SystemCliProcessRunner();

  @override
  ProcessResult run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
  }) {
    return Process.runSync(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      runInShell: Platform.isWindows,
    );
  }
}
