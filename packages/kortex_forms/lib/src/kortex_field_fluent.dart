import 'package:kortex_forms/src/kortex_field.dart';
import 'package:kortex_forms/src/kortex_validator_builder.dart';
import 'package:kortex_forms/src/kortex_validator_shortcuts.dart';

/// Fluent string validation helpers for [KortexField<String>].
///
/// Every method appends its validator to the field chain and returns the same
/// field instance, preserving the `KortexField<String>` static type.
extension KortexStringFieldExtension on KortexField<String> {
  /// Appends a validator failing when the trimmed value is empty.
  KortexField<String> required([String message = 'Required field']) =>
      add(kortexRequired(message));

  /// Appends a validator failing when `value.length < min`.
  KortexField<String> minLength(int min, [String? message]) =>
      add(kortexMinLength(min, message));

  /// Appends a validator failing when `value.length > max`.
  KortexField<String> maxLength(int max, [String? message]) =>
      add(kortexMaxLength(max, message));

  /// Appends a validator failing when `value.length != length`.
  KortexField<String> exactLength(int length, [String? message]) =>
      add(kortexExactLength(length, message));

  /// Appends a validator failing when the value is not a valid email format.
  KortexField<String> email([String message = 'Invalid email']) =>
      add(kortexEmail(message));

  /// Appends a validator failing when the value is not an `http`/`https` URL.
  KortexField<String> url([String message = 'Invalid URL']) =>
      add(kortexUrl(message));

  /// Appends a validator failing when non-digit characters are present.
  KortexField<String> numeric([String message = 'Must contain only digits']) =>
      add(kortexNumeric(message));

  /// Appends a validator failing when non-alphanumeric characters are present.
  KortexField<String> alphanumeric([String message = 'Must be alphanumeric']) =>
      add(kortexAlphanumeric(message));

  /// Appends a validator failing when the value does not match [regex].
  KortexField<String> pattern(RegExp regex, String message) =>
      add(kortexPattern(regex, message));
}

/// Fluent numeric validation helpers for [KortexField] values extending `num`.
extension KortexNumFieldExtension<T extends num> on KortexField<T> {
  /// Appends a validator failing when `value < min`.
  KortexField<T> min(T min, [String? message]) =>
      add(kortexMin<T>(min, message));

  /// Appends a validator failing when `value > max`.
  KortexField<T> max(T max, [String? message]) =>
      add(kortexMax<T>(max, message));

  /// Appends a validator failing when `value < min || value > max`.
  KortexField<T> range(T min, T max, [String? message]) =>
      add(kortexRange<T>(min, max, message));

  /// Appends a validator failing when `value <= 0`.
  KortexField<T> positive([String message = 'Must be greater than zero']) =>
      add(kortexPositive<T>(message));
}

/// Fluent collection validation helpers for [KortexField] of lists.
extension KortexListFieldExtension<E> on KortexField<List<E>> {
  /// Appends a validator failing when the list is empty.
  KortexField<List<E>> notEmpty([
    String message = 'Select at least one item',
  ]) => add(kortexNotEmpty<E, List<E>>(message));

  /// Appends a validator failing when `value.length < min`.
  KortexField<List<E>> minItems(int min, [String? message]) =>
      add(kortexMinItems<E, List<E>>(min, message));

  /// Appends a validator failing when `value.length > max`.
  KortexField<List<E>> maxItems(int max, [String? message]) =>
      add(kortexMaxItems<E, List<E>>(max, message));
}

/// Fluent equality helper for any [KortexField] value type.
extension KortexEqualityFieldExtension<T> on KortexField<T> {
  /// Appends a validator failing when the value differs from [expected].
  ///
  /// The default message matches `KortexValidatorBuilder.equals`.
  KortexField<T> equals(
    T Function() expected, [
    String message = 'Values do not match',
  ]) => add(
    kortexValidator<T>().must((value) => value == expected(), message).build(),
  );
}

/// Fluent validation helpers for nullable [KortexField] instances.
extension KortexNullableFieldExtension<E extends Object> on KortexField<E?> {
  /// Appends a validator failing when the value is `null`.
  KortexField<E?> notNull([String message = 'Required field']) =>
      add(kortexNotNull<E>(message));
}
