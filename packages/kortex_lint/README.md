# kortex_lint

Static analysis lints for [`kortex`](https://pub.dev/packages/kortex), powered by the official Dart `analysis_server_plugin` API.

## Installation

Enable the plugin in `analysis_options.yaml`:

```yaml
plugins:
  kortex_lint: ^0.1.0
```

## Recommended preset

To enable all 4 Kortex lint rules at once, include the bundled preset:

```yaml
include: package:kortex_lint/recommended.yaml
```

The preset enables: void_kortex_side_effect_in_computed, void_kortex_signal_in_build, void_undisposed_kortex_signal, and equire_i_prefix_for_abstractions.

## Rules

### 1. `avoid_kortex_side_effect_in_computed`

A `KortexComputed` derivation must stay pure (read-only). Mutating reactive state inside a computed callback (e.g. `.value = ...`, `++/--`, or mutating collection methods like `add`, `clear`, `removeAt`) is reported.

**Bad**

```dart
final total = KortexComputed<int>(() {
  count.value = 10; // side effect inside computed
  return count.value;
});
```

**Good**

```dart
final total = KortexComputed<int>(() {
  return count.value * 2; // pure derivation
});

final effect = KortexEffect(() {
  count.value = 10; // side effects belong in an effect or controller method
});
```

### 2. `avoid_kortex_signal_in_build`

Reactive primitives must not be created inside `build()` or `buildPage()`. Creating them there recreates state on every rebuild, leaking the previous instance and resetting values.

**Bad**

```dart
class CounterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final count = KortexSignal<int>(0); // recreated on every rebuild
    return Text('${count.value}');
  }
}
```

**Good**

```dart
class CounterController extends IKortexController {
  final count = KortexSignal<int>(0);
}

class CounterPage extends IKortexPage<CounterController> {
  const CounterPage({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return Text('${controller.count.value}');
  }
}
```

### 3. `avoid_undisposed_kortex_signal`

Reactive fields declared in an `IKortexController` must be registered for disposal. A field is considered disposed when it is passed to `autoDispose(...)`, added via `disposeBag.add(...)`, or has `.dispose()` called on it.

**Bad**

```dart
class CounterController extends IKortexController {
  final count = KortexSignal<int>(0); // never disposed
}
```

**Good**

```dart
class CounterController extends IKortexController {
  CounterController() {
    autoDispose(count);
  }

  final count = KortexSignal<int>(0);
}
```

### 4. `require_i_prefix_for_abstractions`

Public `abstract` or `interface` classes must start with the `I` prefix followed by an uppercase letter (e.g. `IUserRepository`). This keeps contracts visually distinct from concrete implementations.

**Bad**

```dart
abstract class UserRepository {
  Future<User> findById(String id);
}
```

**Good**

```dart
abstract interface class IUserRepository {
  Future<User> findById(String id);
}

class UserRepository implements IUserRepository {
  @override
  Future<User> findById(String id) async {
    // ...
  }
}
```

## When to use / When NOT to use

- **When to use**: Kortex projects that want IDE-time feedback for undisposed reactive fields, reactive state created inside `build()`, side effects inside `KortexComputed`, and missing `I` prefix on abstractions.
- **When NOT to use**: projects that do not use `kortex`, or codebases that intentionally manage lifecycle outside `IKortexController`.