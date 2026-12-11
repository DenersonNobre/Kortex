# kortex_forms

Reactive, testable form and field state management for [`kortex`](https://pub.dev/packages/kortex) without `GlobalKey<FormState>`.

## Why `kortex_forms`?

Flutter's built-in `Form` couples validation to `BuildContext` and `GlobalKey<FormState>`, making unit testing form logic harder. `KortexField<T>` and `KortexForm` keep form state, `touched`/`dirty` flags, and validation in pure reactive Dart — testable without widgets.

## Usage

```dart
final email = kortexField<String>(
  '',
  validators: [(v) => v.contains('@') ? null : 'Invalid email'],
);
final form = kortexForm([email]);

if (form.validate()) {
  // submit email.value
}
```

## When to use / When NOT to use

- **When to use**: reactive forms with synchronous validation, `dirty`/`touched` tracking, and safe `reset()` (including nullable fields).
- **When NOT to use**: domain business rules or aggregate invariants (those belong in the domain layer, not in UI validators).


## Validation Scope (Sync-Only)

`kortex_forms` validators (`KortexField` / `KortexForm`) are intentionally synchronous. Asynchronous checks (e.g., server-side uniqueness) belong in the controller layer via `KortexCommand` / `KortexResource` so field validation stays deterministic and free of race conditions.
