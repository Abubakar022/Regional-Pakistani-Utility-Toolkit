import '../models/cnic_info.dart';
import '../models/validation_result.dart';

/// Validates, formats, masks, and extracts metadata from Pakistani CNICs
/// (Computerized National Identity Cards).
///
/// Supports both hyphenated (`XXXXX-XXXXXXX-X`) and unhyphenated
/// (`XXXXXXXXXXXXX`) 13-digit formats.
///
/// ```dart
/// final result = CnicValidator.validate('35202-1234567-1');
/// if (result.isValid) {
///   print(result.data!.province.displayName); // Punjab
///   print(result.data!.gender.displayName);   // Male
/// }
/// ```
abstract final class CnicValidator {
  static final RegExp _cnicPattern = RegExp(r'^(\d{5}-\d{7}-\d|\d{13})$');

  /// Validates [input] as a Pakistani 13-digit CNIC.
  ///
  /// Returns a [ValidationResult] containing [CnicInfo] on success, or a
  /// descriptive error message and code on failure. Never throws.
  static ValidationResult<CnicInfo> validate(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult.invalid(
        'CNIC cannot be empty.',
        errorCode: 'CNIC_EMPTY',
      );
    }

    if (!_cnicPattern.hasMatch(trimmed)) {
      return const ValidationResult.invalid(
        'CNIC must be 13 digits in XXXXX-XXXXXXX-X or XXXXXXXXXXXXX format.',
        errorCode: 'CNIC_INVALID_FORMAT',
      );
    }

    final digits = trimmed.replaceAll('-', '');
    if (digits == '0000000000000') {
      return const ValidationResult.invalid(
        'CNIC cannot be all zeros.',
        errorCode: 'CNIC_ALL_ZEROS',
      );
    }

    final provinceCode = digits[0];
    if (provinceCode == '0') {
      return const ValidationResult.invalid(
        'CNIC cannot start with 0 (invalid province/region code).',
        errorCode: 'CNIC_INVALID_PROVINCE',
      );
    }

    final areaCode = digits.substring(0, 5);
    final familyNumber = digits.substring(5, 12);
    final genderDigit = int.parse(digits[12]);

    final info = CnicInfo(
      digits: digits,
      formatted: '$areaCode-$familyNumber-$genderDigit',
      masked: '$areaCode-*******-$genderDigit',
      gender: CnicGender.fromLastDigit(genderDigit),
      province: CnicProvince.fromCode(provinceCode),
      provinceCode: provinceCode,
      divisionDistrictTehsilCode: areaCode,
      familyNumber: familyNumber,
      genderDigit: genderDigit,
    );

    return ValidationResult.valid(info);
  }

  /// Returns `true` if [input] is a valid Pakistani CNIC.
  static bool isValid(String input) => validate(input).isValid;

  /// Formats a valid CNIC [input] into `XXXXX-XXXXXXX-X`, or returns `null`
  /// if [input] is invalid.
  static String? format(String input) => validate(input).data?.formatted;

  /// Masks a valid CNIC [input] into `XXXXX-*******-X`, or returns `null`
  /// if [input] is invalid.
  static String? mask(String input) => validate(input).data?.masked;
}
