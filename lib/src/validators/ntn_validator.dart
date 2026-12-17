import '../models/ntn_info.dart';
import '../models/validation_result.dart';

/// Validates and formats Pakistani National Tax Numbers (NTN) issued by the
/// Federal Board of Revenue (FBR).
///
/// Accepts `XXXXXXX-X` or `XXXXXXXX` (7-digit registration number plus
/// 1-digit check digit).
///
/// ```dart
/// final result = NtnValidator.validate('1234567-8');
/// if (result.isValid) {
///   print(result.data!.normalized); // 1234567-8
/// }
/// ```
abstract final class NtnValidator {
  static final RegExp _ntnPattern = RegExp(r'^(\d{7}-\d|\d{8})$');

  /// Validates [input] as an FBR NTN. Never throws.
  static ValidationResult<NtnInfo> validate(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult.invalid(
        'NTN cannot be empty.',
        errorCode: 'NTN_EMPTY',
      );
    }

    if (!_ntnPattern.hasMatch(trimmed)) {
      return const ValidationResult.invalid(
        'NTN must be 8 digits in XXXXXXX-X or XXXXXXXX format.',
        errorCode: 'NTN_INVALID_FORMAT',
      );
    }

    final digits = trimmed.replaceAll('-', '');
    if (digits == '00000000') {
      return const ValidationResult.invalid(
        'NTN cannot be all zeros.',
        errorCode: 'NTN_ALL_ZEROS',
      );
    }

    final reg = digits.substring(0, 7);
    final check = digits[7];

    return ValidationResult.valid(
      NtnInfo(
        normalized: '$reg-$check',
        digits: digits,
        registrationNumber: reg,
        checkDigit: check,
      ),
    );
  }

  /// Returns `true` if [input] is a valid Pakistani NTN.
  static bool isValid(String input) => validate(input).isValid;

  /// Formats a valid NTN [input] into `XXXXXXX-X`, or returns `null`.
  static String? format(String input) => validate(input).data?.normalized;
}
