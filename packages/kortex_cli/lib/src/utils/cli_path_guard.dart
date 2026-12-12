import 'dart:io';

import 'cli_errors.dart';

/// Guard that validates names and keeps every generated path inside the
/// target root.
///
/// Validation lives in this guard, invoked by the commands BEFORE the
/// writer, so the [ICliFileWriter] DIP port stays focused on writing only.
class KortexPathGuard {
  static final RegExp _validNamePattern = RegExp(r'^[a-zA-Z0-9_-]+$');
  static final RegExp _drivePrefixPattern = RegExp(r'^[A-Za-z]:[\\/]');

  const KortexPathGuard();

  /// Rejects names outside the whitelist `[a-zA-Z0-9_-]` (no empty names,
  /// spaces, dots or path separators).
  String requireValidName(String name, {String field = 'name'}) {
    if (!_validNamePattern.hasMatch(name)) {
      throw KortexUsageError(
        'Invalid $field "$name": use only letters, digits, "_" or "-" '
        '(no spaces, dots or path separators).',
      );
    }
    return name;
  }

  /// Fails if any target already exists without [force], guaranteeing that
  /// nothing is overwritten or partially written.
  void requireWritable(
    Directory root,
    List<String> relativePaths, {
    required bool force,
  }) {
    for (final relativePath in relativePaths) {
      requireInsideRoot(root, relativePath);
      if (force) continue;
      if (File(_join(root.path, relativePath)).existsSync()) {
        throw KortexIoError(
          'Refusing to overwrite existing file: $relativePath (use --force).',
        );
      }
    }
  }

  /// Rejects `..` segments, absolute paths and any target whose resolved
  /// (normalized) path escapes [root].
  void requireInsideRoot(Directory root, String relativePath) {
    final relative = relativePath.replaceAll('/', Platform.pathSeparator);
    if (_segments(relative).contains('..')) {
      throw KortexUsageError('Path traversal rejected: "$relativePath".');
    }
    if (_isAbsolute(relative)) {
      throw KortexUsageError('Absolute path rejected: "$relativePath".');
    }
    final rootPath = _normalize(root.path);
    final targetPath = _normalize(
      '${root.path}${Platform.pathSeparator}$relative',
    );
    final prefix = '$rootPath${Platform.pathSeparator}';
    if (targetPath != rootPath && !targetPath.startsWith(prefix)) {
      throw KortexUsageError(
        'Path escapes the working directory: "$relativePath".',
      );
    }

    _rejectLinkedSegments(root, relative, relativePath);
  }

  void _rejectLinkedSegments(
    Directory root,
    String relativePath,
    String displayPath,
  ) {
    final canonicalRoot = _canonicalizeRoot(root);
    var candidate = canonicalRoot;
    for (final segment in _segments(relativePath)) {
      if (segment.isEmpty || segment == '.') continue;
      candidate = '$candidate${Platform.pathSeparator}$segment';
      if (FileSystemEntity.typeSync(candidate, followLinks: false) ==
          FileSystemEntityType.link) {
        throw KortexUsageError(
          'Path traverses a symbolic link: "$displayPath".',
        );
      }
    }
  }

  String _canonicalizeRoot(Directory root) {
    var existing = root.absolute;
    final missingSegments = <String>[];
    while (!existing.existsSync()) {
      final parent = existing.parent;
      if (parent.path == existing.path) {
        throw KortexIoError('Could not resolve output root: ${root.path}.');
      }
      final segment = existing.uri.pathSegments
          .where((part) => part.isNotEmpty)
          .last;
      missingSegments.insert(0, segment);
      existing = parent;
    }

    var canonical = existing.resolveSymbolicLinksSync();
    for (final segment in missingSegments) {
      canonical = '$canonical${Platform.pathSeparator}$segment';
    }
    return canonical;
  }

  bool _isAbsolute(String path) =>
      path.startsWith(Platform.pathSeparator) ||
      _drivePrefixPattern.hasMatch(path);

  String _join(String rootPath, String relativePath) =>
      '$rootPath${Platform.pathSeparator}'
      '${relativePath.replaceAll('/', Platform.pathSeparator)}';

  List<String> _segments(String path) => path.split(Platform.pathSeparator);

  /// Lexically resolves `.` and `..` segments so the containment check
  /// compares resolved paths instead of raw string prefixes.
  String _normalize(String path) {
    final drivePrefix = _drivePrefix(path);
    final stack = <String>[];
    for (final segment in _segments(path.substring(drivePrefix.length))) {
      if (segment.isEmpty || segment == '.') continue;
      if (segment == '..') {
        if (stack.isNotEmpty) stack.removeLast();
        continue;
      }
      stack.add(segment);
    }
    return drivePrefix + stack.join(Platform.pathSeparator);
  }

  String _drivePrefix(String path) {
    final match = _drivePrefixPattern.firstMatch(path);
    if (match == null) return '';
    return path.substring(0, match.end);
  }
}
