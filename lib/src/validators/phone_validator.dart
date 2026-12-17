import '../models/validation_result.dart';
import '../telecom/phone_info.dart';
import '../telecom/telecom_operator.dart';

/// Validates and normalizes Pakistani mobile phone numbers and detects their
/// telecom operator.
///
/// Supports the following input formats (with optional spaces or hyphens):
/// - `+923XXXXXXXXX`
/// - `00923XXXXXXXXX`
/// - `03XXXXXXXXX`
/// - `3XXXXXXXXX`
///
/// ```dart
/// final result = PhoneValidator.validate('+92 300 1234567');
/// if (result.isValid) {
///   print(result.data!.localFormat); // 03001234567
///   print(result.data!.operator);    // TelecomOperator.jazz
/// }
/// ```
abstract final class PhoneValidator {
  static final RegExp _allowedChars = RegExp(r'^[\d\s\-()+]+$');

  /// Validates [input] as a Pakistani mobile phone number.
  ///
  /// When [requireKnownOperator] is `true`, numbers whose 4-digit prefix
  /// does not match a known [TelecomOperator] are rejected with
  /// `PHONE_UNKNOWN_OPERATOR`.
  static ValidationResult<PhoneInfo> validate(
    String input, {
    bool requireKnownOperator = false,
  }) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult.invalid(
        'Phone number cannot be empty.',
        errorCode: 'PHONE_EMPTY',
      );
    }

    if (!_allowedChars.hasMatch(trimmed)) {
      return const ValidationResult.invalid(
        'Phone number contains invalid characters.',
        errorCode: 'PHONE_INVALID_CHARACTERS',
      );
    }

    // Reject '+' anywhere other than the very beginning.
    if (trimmed.indexOf('+', 1) != -1) {
      return const ValidationResult.invalid(
        'Invalid placement of "+" in phone number.',
        errorCode: 'PHONE_INVALID_FORMAT',
      );
    }

    var digits = trimmed.replaceAll(RegExp(r'\D'), '');

    if (trimmed.startsWith('+')) {
      if (!digits.startsWith('92')) {
        return const ValidationResult.invalid(
          'International phone number must use Pakistan country code +92.',
          errorCode: 'PHONE_INVALID_COUNTRY_CODE',
        );
      }
      digits = digits.substring(2);
    } else if (digits.startsWith('0092')) {
      digits = digits.substring(4);
    } else if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    if (digits.length != 10 || !digits.startsWith('3')) {
      return const ValidationResult.invalid(
        'Pakistani mobile number must have 10 national digits starting with 3 '
        '(e.g. 03001234567 or +923001234567).',
        errorCode: 'PHONE_INVALID_LENGTH_OR_PREFIX',
      );
    }

    final localFormat = '0$digits';
    final prefix = localFormat.substring(0, 4);
    final subscriber = digits.substring(3);
    final operator = TelecomDetector.detect(localFormat);

    if (requireKnownOperator && operator == TelecomOperator.unknown) {
      return const ValidationResult.invalid(
        'Unrecognized Pakistani mobile network prefix.',
        errorCode: 'PHONE_UNKNOWN_OPERATOR',
      );
    }

    return ValidationResult.valid(
      PhoneInfo(
        nationalDigits: digits,
        localFormat: localFormat,
        localDashedFormat: '$prefix-$subscriber',
        e164Format: '+92$digits',
        internationalFormat: '+92 ${digits.substring(0, 3)} $subscriber',
        prefix: prefix,
        operator: operator,
      ),
    );
  }

  /// Returns `true` if [input] is a valid Pakistani mobile number.
  static bool isValid(
    String input, {
    bool requireKnownOperator = false,
  }) =>
      validate(input, requireKnownOperator: requireKnownOperator).isValid;

  /// Normalizes a valid [input] to E.164 format (`+923XXXXXXXXX`), or returns
  /// `null` if [input] is invalid.
  static String? toE164(String input) => validate(input).data?.e164Format;

  /// Normalizes a valid [input] to 11-digit local format (`03XXXXXXXXX`), or
  /// returns `null` if [input] is invalid.
  static String? toLocal(String input) => validate(input).data?.localFormat;
}
