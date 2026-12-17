/// Geographic postal region derived from the leading digits of a
/// Pakistani 5-digit postal code (Pakistan Post).
enum PostalRegion {
  /// Islamabad Capital Territory (`44000`–`45999`).
  islamabad('Islamabad Capital Territory'),

  /// Punjab (`30000`–`43999`, `46000`–`64999`).
  punjab('Punjab'),

  /// Sindh (`65000`–`79999`).
  sindh('Sindh'),

  /// Khyber Pakhtunkhwa (`12000`–`29999`).
  kpk('Khyber Pakhtunkhwa'),

  /// Balochistan (`80000`–`92999`).
  balochistan('Balochistan'),

  /// Azad Jammu & Kashmir (`10000`–`11999`).
  azadKashmir('Azad Jammu & Kashmir'),

  /// Gilgit-Baltistan (`15000`–`16999` / `14000`–`15999` northern range).
  gilgitBaltistan('Gilgit-Baltistan');

  /// Official human-readable name of the postal region.
  final String displayName;

  const PostalRegion(this.displayName);
}

/// Immutable value object representing a validated Pakistani 5-digit
/// postal code.
///
/// ```dart
/// final result = PostalCodeValidator.validate('54000');
/// final info = result.data!;
/// print(info.region);    // PostalRegion.punjab
/// print(info.majorCity); // Lahore
/// ```
final class PostalCodeInfo {
  /// Five-digit postal code string (e.g. `'54000'`).
  final String code;

  /// Geographic [PostalRegion] inferred from the code range.
  final PostalRegion region;

  /// Major city associated with the postal code prefix, if known.
  final String? majorCity;

  /// Creates an immutable [PostalCodeInfo] instance.
  const PostalCodeInfo({
    required this.code,
    required this.region,
    this.majorCity,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostalCodeInfo &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() =>
      'PostalCodeInfo(code: $code, region: ${region.displayName}'
      '${majorCity != null ? ', majorCity: $majorCity' : ''})';
}
