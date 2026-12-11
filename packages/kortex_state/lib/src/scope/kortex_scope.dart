/// Dependency scope bound to the widget tree (`KortexScope`).
///
/// SRP: materialize `KortexProvider`s (eager/`lazy`/`.value`), resolve among
/// siblings and ancestors with cycle detection, and dispose in LIFO order on
/// unmount or when providers change. It does NOT do signal reactivity, UI or
/// routing.
///
/// Patterns: Scoped Service Locator (always through `BuildContext`) +
/// versioned `InheritedWidget` for `watch` + deterministic LIFO disposal.
/// Dependencies: `package:flutter/widgets.dart` + internal layers.
library;

import '../reactive/kortex_controller.dart';

import 'package:flutter/widgets.dart';

import 'kortex_provider.dart';

/// Scope providing dependencies to the subtree.
///
/// Resolution (`read`/`watch`) always goes through `BuildContext`, never
/// globally. Instances survive parent rebuilds while the provider objects
/// are the same; replacing them disposes everything and recreates it.
class KortexScope extends StatefulWidget {
  /// Creates the scope with [providers], [overrides] and the subtree [child].
  ///
  /// [overrides] replace providers of the same `Type` (fakes in tests).
  const KortexScope({
    super.key,
    required this.providers,
    this.overrides = const [],
    required this.child,
  });

  /// Creation definitions (order preserved; siblings resolve each other).
  final List<KortexProvider<dynamic>> providers;

  /// Replacements by `Type` (they take precedence over [providers]).
  final List<KortexProvider<dynamic>> overrides;

  /// Subtree with access to the instances.
  final Widget child;

  /// Resolves [T] in the closest ancestor scope that owns it.
  ///
  /// With `listen: true`, rebuilds the caller whenever any ancestor scope
  /// updates its providers.
  static T resolveKortexDependency<T>(
    BuildContext context, {
    required bool listen,
  }) {
    final state = context.findAncestorStateOfType<_KortexScopeState>();
    if (state == null) {
      throw StateError(_noScopeMessage<T>());
    }
    final (instance, owner) = state._resolveWithOwner<T>();
    if (listen) {
      owner._dependOnType(context, T);
    }
    return instance;
  }

  static String _noScopeMessage<T>() =>
      'KortexScope: no ancestor KortexScope to resolve $T. '
      'Wrap the subtree in a KortexScope with KortexProvider<$T>.';

  /// Captures the instances visible above [context] for an `Overlay`.
  ///
  /// Used in `showDialog`/`showModalBottomSheet`: builds a `KortexScope` with
  /// `KortexProvider.value` (without transferring `dispose` ownership).
  /// Only already materialized instances are captured.
  static KortexScope capture({
    required BuildContext context,
    required Widget child,
  }) {
    final collected = <Type, Object?>{};
    var state = context.findAncestorStateOfType<_KortexScopeState>();
    while (state != null) {
      for (final entry in state._instances.entries) {
        collected.putIfAbsent(entry.key, () => entry.value);
      }
      state = state._parentScope;
    }
    return KortexScope(
      providers: [
        for (final entry in collected.entries)
          _CapturedProvider(entry.key, entry.value),
      ],
      child: child,
    );
  }

  @override
  State<KortexScope> createState() => _KortexScopeState();
}

/// Reader delegating to the owning scope state.
class _ScopeReader implements IKortexScopeReader {
  _ScopeReader(this._state);

  final _KortexScopeState _state;

  @override
  T read<T>() => _state._resolve<T>();
}

/// Versioned marker: `watch` rebuilds only when the watched [Type] changes.
class _KortexInherited extends InheritedModel<Type> {
  const _KortexInherited({required this.versions, required super.child});

  final Map<Type, int> versions;

  @override
  bool updateShouldNotify(_KortexInherited oldWidget) =>
      !_sameVersions(versions, oldWidget.versions);

  @override
  bool updateShouldNotifyDependent(
    _KortexInherited oldWidget,
    Set<Type> dependencies,
  ) {
    for (final type in dependencies) {
      if ((versions[type] ?? 0) != (oldWidget.versions[type] ?? 0)) {
        return true;
      }
    }
    return false;
  }

  static bool _sameVersions(Map<Type, int> a, Map<Type, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}

/// Captured value provider with an explicit type token.
///
/// `KortexProvider<dynamic>.value` would lose the `Type` (becoming
/// `dynamic`) and never match on resolution — here the token travels with
/// the value.
class _CapturedProvider extends KortexProvider<dynamic> {
  _CapturedProvider(Type type, Object? value)
    : _type = type,
      super.value(value: value);

  final Type _type;

  @override
  Type get type => _type;
}

class _KortexScopeState extends State<KortexScope> {
  static const _disposedMessage = 'KortexScope used after dispose()';

  final Map<Type, Object?> _instances = {};
  final List<Type> _creationOrder = [];
  final List<Type> _resolving = [];
  late Map<Type, KortexProvider<dynamic>> _effective;
  late final _ScopeReader _reader;
  final Map<Type, int> _versions = {};
  var _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _reader = _ScopeReader(this);
    _rebuildEffective();
  }

  @override
  void didUpdateWidget(KortexScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_sameProviders(oldWidget)) {
      return;
    }
    final previous = Map<Type, KortexProvider<dynamic>>.of(_effective);
    _disposeAll();
    _rebuildEffective();
    _initEager();
    final changedTypes = <Type>{...previous.keys, ..._effective.keys};
    for (final type in changedTypes) {
      final prev = previous[type];
      final curr = _effective[type];
      if (prev == null || curr == null || !_sameProviderConfig(curr, prev)) {
        _versions[type] = (_versions[type] ?? 0) + 1;
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    assert(() {
      KortexDebugLog.emit('[KortexScope] disposed');
      return true;
    }());
    _disposeAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _initEager();
    return _KortexInherited(
      versions: Map<Type, int>.unmodifiable(_versions),
      child: widget.child,
    );
  }

  T _resolve<T>() => _resolveWithOwner<T>().$1;

  (T, _KortexScopeState) _resolveWithOwner<T>() {
    if (_isDisposed) throw StateError(_disposedMessage);
    final provider = _effective[T];
    if (provider != null) {
      return (_materialize<T>(provider), this);
    }
    final parent = _parentScope;
    if (parent != null) {
      return parent._resolveWithOwner<T>();
    }
    throw StateError(_missingProviderMessage<T>());
  }

  void _dependOnType(BuildContext context, Type type) {
    context.visitAncestorElements((element) {
      if (element is InheritedElement &&
          element.widget is _KortexInherited &&
          element.findAncestorStateOfType<_KortexScopeState>() == this) {
        context.dependOnInheritedElement(element, aspect: type);
        return false;
      }
      return true;
    });
  }

  _KortexScopeState? get _parentScope =>
      context.findAncestorStateOfType<_KortexScopeState>();

  void _rebuildEffective() {
    final effective = <Type, KortexProvider<dynamic>>{};
    for (final provider in widget.providers) {
      effective[provider.type] = provider;
    }
    for (final override in widget.overrides) {
      effective[override.type] = override;
    }
    _effective = effective;
  }

  void _initEager() {
    for (final type in _effective.keys) {
      _materializeDynamic(type);
    }
  }

  bool _sameProviders(KortexScope oldWidget) {
    if (!_sameList(widget.providers, oldWidget.providers)) {
      return false;
    }
    return _sameList(widget.overrides, oldWidget.overrides);
  }

  bool _sameList(
    List<KortexProvider<dynamic>> current,
    List<KortexProvider<dynamic>> previous,
  ) {
    if (identical(current, previous)) {
      return true;
    }
    if (current.length != previous.length) {
      return false;
    }
    for (var i = 0; i < current.length; i++) {
      if (!identical(current[i], previous[i])) {
        return false;
      }
    }
    return true;
  }

  bool _sameProviderConfig(
    KortexProvider<dynamic> current,
    KortexProvider<dynamic> previous,
  ) {
    if (identical(current, previous)) return true;
    if (current.type != previous.type ||
        current.isLazy != previous.isLazy ||
        current.isValue != previous.isValue) {
      return false;
    }
    if (current.isValue) {
      return identical(current.value, previous.value);
    }
    return false;
  }

  void _materializeDynamic(Type type) {
    final provider = _effective[type];
    if (provider == null || provider.isLazy) {
      return;
    }
    if (_instances.containsKey(type)) {
      return;
    }
    if (provider.isValue) {
      _instances[type] = provider.value;
      _creationOrder.add(type);
      return;
    }
    _createDynamic(type, provider);
  }

  T _materialize<T>(KortexProvider<dynamic> provider) {
    if (_instances.containsKey(T)) {
      return _instances[T] as T;
    }
    if (provider.isValue) {
      return _storeValue<T>(provider);
    }
    return _createDynamic(T, provider) as T;
  }

  Object? _createDynamic(Type type, KortexProvider<dynamic> provider) {
    if (_resolving.contains(type)) {
      throw StateError(_cycleMessage(type));
    }
    _resolving.add(type);
    try {
      final instance = provider.createInstance(_reader);
      _instances[type] = instance;
      _creationOrder.add(type);
      return instance;
    } finally {
      _resolving.remove(type);
    }
  }

  T _storeValue<T>(KortexProvider<dynamic> provider) {
    final value = provider.value as T;
    _instances[T] = value;
    _creationOrder.add(T);
    return value;
  }

  void _disposeAll() {
    for (var i = _creationOrder.length - 1; i >= 0; i--) {
      _disposeInstance(_creationOrder[i]);
    }
    _creationOrder.clear();
    _instances.clear();
  }

  void _disposeInstance(Type type) {
    final provider = _effective[type];
    if (provider == null) {
      return;
    }
    provider.disposeInstance(_instances[type]);
  }

  String _missingProviderMessage<T>() =>
      'KortexScope: no KortexProvider<$T> found in the tree. '
      'Register it in an ancestor KortexScope.';

  String _cycleMessage(Type type) =>
      'KortexScope: circular dependency detected: '
      '${[..._resolving, type].join(' -> ')}.';
}
