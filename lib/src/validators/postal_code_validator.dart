import '../models/postal_code_info.dart';
import '../models/validation_result.dart';

/// Validates Pakistani 5-digit postal codes (Pakistan Post) and resolves
/// their geographic [PostalRegion] and major city when known.
///
/// ```dart
/// final result = PostalCodeValidator.validate('54000');
/// if (result.isValid) {
///   print(result.data!.region.displayName); // Punjab
///   print(result.data!.majorCity);          // Lahore
/// }
/// ```
abstract final class PostalCodeValidator {
  static final RegExp _postalPattern = RegExp(r'^\d{5}$');

  static const Map<String, String> _majorCityByPrefix2 = {
    '10': 'Mirpur',
    '13': 'Muzaffarabad',
    '15': 'Gilgit',
    '17': 'Swat',
    '19': 'Mardan',
    '22': 'Abbottabad',
    '25': 'Peshawar',
    '38': 'Faisalabad',
    '44': 'Islamabad',
    '46': 'Rawalpindi',
    '51': 'Sialkot',
    '52': 'Gujranwala',
    '54': 'Lahore',
    '60': 'Multan',
    '63': 'Bahawalpur',
    '71': 'Hyderabad',
    '74': 'Karachi',
    '75': 'Karachi',
    '87': 'Quetta',
  };

  /// Validates [input] as a 5-digit Pakistani postal code. Never throws.
  static ValidationResult<PostalCodeInfo> validate(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult.invalid(
        'Postal code cannot be empty.',
        errorCode: 'POSTAL_EMPTY',
      );
    }

    if (!_postalPattern.hasMatch(trimmed)) {
      return const ValidationResult.invalid(
        'Pakistani postal code must be exactly 5 digits.',
        errorCode: 'POSTAL_INVALID_FORMAT',
      );
    }

    final numeric = int.parse(trimmed);
    if (numeric < 10000 || numeric > 92999) {
      return const ValidationResult.invalid(
        'Pakistani postal code must be between 10000 and 92999.',
        errorCode: 'POSTAL_OUT_OF_RANGE',
      );
    }

    final region = _resolveRegion(numeric);
    final majorCity = _majorCityByPrefix2[trimmed.substring(0, 2)];

    return ValidationResult.valid(
      PostalCodeInfo(
        code: trimmed,
        region: region,
        majorCity: majorCity,
      ),
    );
  }

  /// Returns `true` if [input] is a valid Pakistani postal code.
  static bool isValid(String input) => validate(input).isValid;

  static PostalRegion _resolveRegion(int code) {
    if (code >= 44000 && code <= 45999) {
      return PostalRegion.islamabad;
    }
    if (code >= 10000 && code <= 13999) {
      return PostalRegion.azadKashmir;
    }
    if (code >= 15000 && code <= 16999) {
      return PostalRegion.gilgitBaltistan;
    }
    if (code >= 14000 && code <= 29999) {
      return PostalRegion.kpk;
    }
    if (code >= 65000 && code <= 79999) {
      return PostalRegion.sindh;
    }
    if (code >= 80000 && code <= 92999) {
      return PostalRegion.balochistan;
    }
    return PostalRegion.punjab;
  }
}
