import 'package:kortex_forms/src/kortex_field.dart';
import 'package:kortex_forms/src/kortex_validator_builder.dart';

/// Returns a ready-to-use required [String] validator.
KortexValidator<String> kortexRequired([String message = 'Required field']) =>
    kortexValidator<String>().required(message).build();

/// Returns a [String] validator failing when `value.length < min`.
KortexValidator<String> kortexMinLength(int min, [String? message]) =>
    kortexValidator<String>().minLength(min, message).build();

/// Returns a [String] validator failing when `value.length > max`.
KortexValidator<String> kortexMaxLength(int max, [String? message]) =>
    kortexValidator<String>().maxLength(max, message).build();

/// Returns a [String] validator failing when `value.length != length`.
KortexValidator<String> kortexExactLength(int length, [String? message]) =>
    kortexValidator<String>().exactLength(length, message).build();

/// Returns a [String] validator failing on basic invalid email formats.
KortexValidator<String> kortexEmail([String message = 'Invalid email']) =>
    kortexValidator<String>().email(message).build();

/// Returns a [String] validator failing when the value is not an http(s) URL.
KortexValidator<String> kortexUrl([String message = 'Invalid URL']) =>
    kortexValidator<String>().url(message).build();

/// Returns a [String] validator failing when non-digit characters are present.
KortexValidator<String> kortexNumeric([
  String message = 'Must contain only digits',
]) => kortexValidator<String>().numeric(message).build();

/// Returns a [String] validator failing when non-alphanumeric characters are
/// present.
KortexValidator<String> kortexAlphanumeric([
  String message = 'Must be alphanumeric',
]) => kortexValidator<String>().alphanumeric(message).build();

/// Returns a [String] validator failing when the value does not match [regex].
KortexValidator<String> kortexPattern(RegExp regex, String message) =>
    kortexValidator<String>().pattern(regex, message).build();

/// Returns a [String] validator failing when the value differs from [expected].
KortexValidator<String> kortexEquals(
  String Function() expected, [
  String message = 'Values do not match',
]) => kortexValidator<String>().equals(expected, message).build();

/// Returns a numeric validator failing when `value < min`.
KortexValidator<T> kortexMin<T extends num>(T min, [String? message]) =>
    kortexValidator<T>().min(min, message).build();

/// Returns a numeric validator failing when `value > max`.
KortexValidator<T> kortexMax<T extends num>(T max, [String? message]) =>
    kortexValidator<T>().max(max, message).build();

/// Returns a numeric validator failing when `value < min || value > max`.
KortexValidator<T> kortexRange<T extends num>(
  T min,
  T max, [
  String? message,
]) => kortexValidator<T>().range(min, max, message).build();

/// Returns a numeric validator failing when `value <= 0`.
KortexValidator<T> kortexPositive<T extends num>([
  String message = 'Must be greater than zero',
]) => kortexValidator<T>().positive(message).build();

/// Returns a collection validator failing when the collection is empty.
KortexValidator<T> kortexNotEmpty<E, T extends Iterable<E>>([
  String message = 'Select at least one item',
]) => kortexValidator<T>().notEmpty(message).build();

/// Returns a collection validator failing when `value.length < min`.
KortexValidator<T> kortexMinItems<E, T extends Iterable<E>>(
  int min, [
  String? message,
]) => kortexValidator<T>().minItems(min, message).build();

/// Returns a collection validator failing when `value.length > max`.
KortexValidator<T> kortexMaxItems<E, T extends Iterable<E>>(
  int max, [
  String? message,
]) => kortexValidator<T>().maxItems(max, message).build();

/// Returns a nullable validator failing when the value is `null`.
KortexValidator<E?> kortexNotNull<E extends Object>([
  String message = 'Required field',
]) => kortexValidator<E?>().notNull(message).build();
