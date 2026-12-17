/// Immutable value object representing a validated Pakistani NTN
/// (National Tax Number) issued by the Federal Board of Revenue (FBR).
///
/// An NTN consists of a 7-digit registration number followed by a 1-digit
/// check digit (`XXXXXXX-X`).
///
/// ```dart
/// final result = NtnValidator.validate('1234567-8');
/// final info = result.data!;
/// print(info.normalized); // 1234567-8
/// print(info.digits);     // 12345678
/// ```
final class NtnInfo {
  /// Standard hyphenated NTN format `XXXXXXX-X`.
  final String normalized;

  /// Raw 8-digit NTN string without hyphen.
  final String digits;

  /// Seven-digit FBR registration number.
  final String registrationNumber;

  /// Single trailing check digit.
  final String checkDigit;

  /// Creates an immutable [NtnInfo] instance.
  const NtnInfo({
    required this.normalized,
    required this.digits,
    required this.registrationNumber,
    required this.checkDigit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NtnInfo &&
          runtimeType == other.runtimeType &&
          digits == other.digits;

  @override
  int get hashCode => digits.hashCode;

  @override
  String toString() => 'NtnInfo(normalized: $normalized)';
}
