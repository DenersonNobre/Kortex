import 'dart:io';

/// Reads one answer from an interactive CLI prompt.
typedef CliPromptReader = String? Function(String prompt);

/// Writes [prompt] and reads an answer from standard input.
String? terminalCliPromptReader(String prompt) {
  if (!stdin.hasTerminal) return null;
  stdout.write(prompt);
  return stdin.readLineSync();
}
