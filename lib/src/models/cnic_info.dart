/// Gender derived from the final digit of a Pakistani CNIC.
///
/// Per NADRA's CNIC numbering scheme, an odd final digit indicates [male]
/// and an even final digit indicates [female].
///
/// ```dart
/// final gender = CnicGender.fromLastDigit(1); // CnicGender.male
/// ```
enum CnicGender {
  /// Male cardholder (odd final digit: 1, 3, 5, 7, 9).
  male('Male'),

  /// Female cardholder (even final digit: 0, 2, 4, 6, 8).
  female('Female');

  /// Human-readable display label for the gender.
  final String displayName;

  const CnicGender(this.displayName);

  /// Derives [CnicGender] from the 13th [digit] (`0`–`9`) of a CNIC.
  factory CnicGender.fromLastDigit(int digit) =>
      digit.isOdd ? CnicGender.male : CnicGender.female;
}

/// Province or administrative territory encoded in the first digit of a CNIC.
///
/// ```dart
/// final province = CnicProvince.fromCode('3'); // CnicProvince.punjab
/// ```
enum CnicProvince {
  /// Khyber Pakhtunkhwa (prefix `1`).
  kpk('1', 'Khyber Pakhtunkhwa'),

  /// Merged Districts / Ex-FATA (prefix `2`).
  fata('2', 'Merged Districts (Ex-FATA)'),

  /// Punjab (prefix `3`).
  punjab('3', 'Punjab'),

  /// Sindh (prefix `4`).
  sindh('4', 'Sindh'),

  /// Balochistan (prefix `5`).
  balochistan('5', 'Balochistan'),

  /// Islamabad Capital Territory (prefix `6`).
  islamabad('6', 'Islamabad Capital Territory'),

  /// Gilgit-Baltistan (prefix `7`).
  gilgitBaltistan('7', 'Gilgit-Baltistan'),

  /// Azad Jammu & Kashmir (prefix `8`).
  azadKashmir('8', 'Azad Jammu & Kashmir'),

  /// Unrecognized or non-standard region prefix (`0` or `9`).
  unknown('', 'Unknown Region');

  /// Single-digit NADRA region prefix (`1`–`8`), or empty for [unknown].
  final String code;

  /// Official human-readable name of the province or territory.
  final String displayName;

  const CnicProvince(this.code, this.displayName);

  /// Resolves a [CnicProvince] from the first character [code] of a CNIC.
  factory CnicProvince.fromCode(String code) {
    for (final province in CnicProvince.values) {
      if (province.code.isNotEmpty && province.code == code) {
        return province;
      }
    }
    return CnicProvince.unknown;
  }
}

/// Immutable value object representing a validated Pakistani CNIC
/// (Computerized National Identity Card).
///
/// ```dart
/// final result = CnicValidator.validate('35202-1234567-1');
/// final info = result.data!;
/// print(info.formatted); // 35202-1234567-1
/// print(info.masked);    // 35202-*******-1
/// print(info.gender);    // CnicGender.male
/// print(info.province);  // CnicProvince.punjab
/// ```
final class CnicInfo {
  /// Raw 13-digit CNIC string without hyphens (e.g. `'3520212345671'`).
  final String digits;

  /// Standard hyphenated format `XXXXX-XXXXXXX-X`.
  final String formatted;

  /// Privacy-masked format `XXXXX-*******-X`.
  final String masked;

  /// Cardholder gender derived from the 13th digit.
  final CnicGender gender;

  /// Province or administrative territory derived from the 1st digit.
  final CnicProvince province;

  /// First digit representing the province/territory code.
  final String provinceCode;

  /// First 5 digits representing division, district, and tehsil.
  final String divisionDistrictTehsilCode;

  /// Middle 7 digits representing the family registration number.
  final String familyNumber;

  /// Final digit (`0`–`9`) encoding gender.
  final int genderDigit;

  /// Creates an immutable [CnicInfo] instance.
  const CnicInfo({
    required this.digits,
    required this.formatted,
    required this.masked,
    required this.gender,
    required this.province,
    required this.provinceCode,
    required this.divisionDistrictTehsilCode,
    required this.familyNumber,
    required this.genderDigit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CnicInfo &&
          runtimeType == other.runtimeType &&
          digits == other.digits;

  @override
  int get hashCode => digits.hashCode;

  @override
  String toString() =>
      'CnicInfo(formatted: $formatted, province: ${province.displayName}, '
      'gender: ${gender.displayName})';
}
