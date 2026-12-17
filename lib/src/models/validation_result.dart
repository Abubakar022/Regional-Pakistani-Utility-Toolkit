/// A structured, immutable result returned by all validators in `pak_core_utils`.
///
/// Instead of throwing exceptions on invalid user input, validators return a
/// [ValidationResult] containing either the parsed [data] on success or a
/// descriptive [errorMessage] and machine-readable [errorCode] on failure.
///
/// ```dart
/// final result = CnicValidator.validate('35202-1234567-1');
/// if (result.isValid) {
///   print(result.data!.province);
/// } else {
///   print('${result.errorCode}: ${result.errorMessage}');
/// }
/// ```
final class ValidationResult<T> {
  /// Whether the input passed validation.
  final bool isValid;

  /// Human-readable error message when [isValid] is `false`, otherwise `null`.
  final String? errorMessage;

  /// Machine-readable error code when [isValid] is `false`, otherwise `null`.
  final String? errorCode;

  /// Parsed and normalized value object when [isValid] is `true`, otherwise `null`.
  final T? data;

  /// Creates a successful [ValidationResult] wrapping [data].
  const ValidationResult.valid(this.data)
      : isValid = true,
        errorMessage = null,
        errorCode = null;

  /// Creates a failed [ValidationResult] with an [errorMessage] and optional [errorCode].
  const ValidationResult.invalid(
    this.errorMessage, {
    this.errorCode,
  })  : isValid = false,
        data = null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ValidationResult<T> &&
          runtimeType == other.runtimeType &&
          isValid == other.isValid &&
          errorMessage == other.errorMessage &&
          errorCode == other.errorCode &&
          data == other.data;

  @override
  int get hashCode => Object.hash(isValid, errorMessage, errorCode, data);

  @override
  String toString() => isValid
      ? 'ValidationResult.valid($data)'
      : 'ValidationResult.invalid($errorCode: $errorMessage)';
}
