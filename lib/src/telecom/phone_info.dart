import 'telecom_operator.dart';

/// Immutable value object representing a validated Pakistani mobile number.
///
/// ```dart
/// final result = PhoneValidator.validate('0300-1234567');
/// final info = result.data!;
/// print(info.e164Format);          // +923001234567
/// print(info.localFormat);         // 03001234567
/// print(info.internationalFormat); // +92 300 1234567
/// print(info.operator);            // TelecomOperator.jazz
/// ```
final class PhoneInfo {
  /// Ten-digit national subscriber number starting with `3` (e.g. `'3001234567'`).
  final String nationalDigits;

  /// Eleven-digit local format starting with `03` (e.g. `'03001234567'`).
  final String localFormat;

  /// Hyphenated local format `03XX-XXXXXXX` (e.g. `'0300-1234567'`).
  final String localDashedFormat;

  /// Strict E.164 international format `+923XXXXXXXXX`.
  final String e164Format;

  /// Spaced international display format `+92 3XX XXXXXXX`.
  final String internationalFormat;

  /// Four-digit local prefix (`03XX`).
  final String prefix;

  /// Detected [TelecomOperator] for [prefix].
  final TelecomOperator operator;

  /// Creates an immutable [PhoneInfo] instance.
  const PhoneInfo({
    required this.nationalDigits,
    required this.localFormat,
    required this.localDashedFormat,
    required this.e164Format,
    required this.internationalFormat,
    required this.prefix,
    required this.operator,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhoneInfo &&
          runtimeType == other.runtimeType &&
          nationalDigits == other.nationalDigits;

  @override
  int get hashCode => nationalDigits.hashCode;

  @override
  String toString() =>
      'PhoneInfo(e164: $e164Format, operator: ${operator.displayName})';
}
