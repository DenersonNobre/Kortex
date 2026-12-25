import 'package:kortex_state/kortex_state.dart';

const Object _absent = Object();

/// Synchronous validator returning an error message or `null` when valid.
typedef KortexValidator<T> = String? Function(T value);

/// Reactive form field with validation, `touched`/`dirty` tracking, and `reset()`.
class KortexField<T> implements IKortexDisposable {
  /// Creates a reactive field initialized with [initialValue].
  ///
  /// When [autoValidate] is `true`, every value change re-runs the validators
  /// immediately, even before the field is `touched`, so the error tracks the
  /// value in real time. When `false` (default), validation is only re-run on
  /// value changes after the field is marked `touched`.
  KortexField(
    T initialValue, {
    List<KortexValidator<T>> validators = const [],
    KortexEquals<T>? equals,
    this.autoValidate = false,
  }) : _initialValue = initialValue,
       _validators = List.of(validators),
       _value = KortexSignal<T>(initialValue, equals: equals),
       _touched = KortexSignal<bool>(false),
       _dirty = KortexSignal<bool>(false),
       _error = KortexSignal<String?>(null);

  /// Whether value changes revalidate immediately without requiring `touched`.
  final bool autoValidate;

  final T _initialValue;
  final List<KortexValidator<T>> _validators;
  final KortexSignal<T> _value;
  final KortexSignal<bool> _touched;
  final KortexSignal<bool> _dirty;
  final KortexSignal<String?> _error;

  /// Read-only reactive view of the field value.
  IKortex<T> get valueSignal => _value.readonly;

  /// Read-only reactive view of whether the field was blurred or validated.
  IKortex<bool> get touched => _touched.readonly;

  /// Read-only reactive view of whether the value was modified by user input.
  IKortex<bool> get dirty => _dirty.readonly;

  /// Read-only reactive view of the current validation error, if any.
  IKortex<String?> get error => _error.readonly;

  /// Current field value (tracked when read inside `KortexWatch`/`KortexComputed`).
  T get value => _value.value;

  /// Appends [validator] to the end of the validation chain and returns this
  /// field.
  ///
  /// The added validator is not executed immediately: like validators passed
  /// to the constructor, it runs on the next [validate] call, `isValid` check,
  /// or value change (when `touched` or [autoValidate] applies).
  KortexField<T> add(KortexValidator<T> validator) {
    _validators.add(validator);
    return this;
  }

  /// Updates the field value, marks it `dirty`, and re-validates if `touched`
  /// or when [autoValidate] is `true`.
  set value(T next) {
    kortexBatch(() {
      _value.value = next;
      _dirty.value = true;
      if (autoValidate || _touched.peek()) {
        _error.value = _runValidators(next);
      }
    });
  }

  /// Whether the current value passes all validators.
  bool get isValid => _runValidators(_value.value) == null;

  /// Marks the field as `touched`.
  void markTouched() {
    _touched.value = true;
  }

  /// Marks the field as `touched`, runs all validators, and returns `isValid`.
  bool validate() {
    final nextError = _runValidators(_value.peek());
    kortexBatch(() {
      _touched.value = true;
      _error.value = nextError;
    });
    return nextError == null;
  }

  /// Resets the field to [nextValue] (or `initialValue` when omitted) and
  /// clears flags/errors.
  void reset([Object? nextValue = _absent]) {
    final resolved = identical(nextValue, _absent)
        ? _initialValue
        : nextValue as T;
    kortexBatch(() {
      _value.value = resolved;
      _touched.value = false;
      _dirty.value = false;
      _error.value = null;
    });
  }

  String? _runValidators(T candidate) {
    for (final validator in _validators) {
      final message = validator(candidate);
      if (message != null) return message;
    }
    return null;
  }

  @override
  void dispose() {
    _value.dispose();
    _touched.dispose();
    _dirty.dispose();
    _error.dispose();
  }
}

/// Ergonomic shortcut for creating a [KortexField].
KortexField<T> kortexField<T>(
  T initialValue, {
  List<KortexValidator<T>> validators = const [],
  KortexEquals<T>? equals,
  bool autoValidate = false,
}) => KortexField<T>(
  initialValue,
  validators: validators,
  equals: equals,
  autoValidate: autoValidate,
);

/// Extension-based shortcut creating a [KortexField] from any non-null value.
///
/// The receiver becomes the field's initial value. Because `T extends Object`,
/// nullable values (like `String?`) cannot use this extension, preventing
/// accidental null initial values.
extension KortexFieldExtension<T extends Object> on T {
  /// Creates a [KortexField] initialized with this value.
  ///
  /// When [required] is provided and `T` is `String`, a required validator
  /// that trims and rejects empty strings is prepended to [validators]. For
  /// other types [required] is ignored.
  ///
  /// When [autoValidate] is `true`, value changes revalidate immediately
  /// without requiring the field to be `touched`.
  KortexField<T> kortexField({
    String? required,
    List<KortexValidator<T>> validators = const [],
    bool autoValidate = false,
  }) {
    final effectiveValidators = <KortexValidator<T>>[
      if (required != null && T == String)
        (value) => (value as String).trim().isEmpty ? required : null,
      ...validators,
    ];
    return KortexField<T>(
      this,
      validators: effectiveValidators,
      autoValidate: autoValidate,
    );
  }
}
