/// Immutable value object representing a validated Pakistani IBAN
/// (International Bank Account Number).
///
/// Pakistani IBANs are always 24 characters long in the format:
/// `PK` + 2 check digits + 4-letter bank code + 16-character account number.
///
/// ```dart
/// final result = IbanValidator.validate('PK36 SCBL 0000 0011 2345 6702');
/// final info = result.data!;
/// print(info.bankCode);   // SCBL
/// print(info.bankName);   // Standard Chartered Bank (Pakistan)
/// print(info.formatted);  // PK36 SCBL 0000 0011 2345 6702
/// ```
final class IbanInfo {
  /// Normalized 24-character uppercase IBAN without spaces.
  final String normalized;

  /// Human-readable 4-character grouped IBAN (`PKXX XXXX XXXX XXXX XXXX XXXX`).
  final String formatted;

  /// Two-letter ISO 3166-1 alpha-2 country code (`'PK'`).
  final String countryCode;

  /// Two-digit ISO 13616 MOD-97-10 check digits.
  final String checkDigits;

  /// Four-letter bank identifier code (e.g. `'SCBL'`, `'HABB'`, `'MEZN'`).
  final String bankCode;

  /// Known Pakistani bank name for [bankCode], or `null` if unlisted.
  final String? bankName;

  /// Sixteen-character Basic Bank Account Number (BBAN) account segment.
  final String accountNumber;

  /// Creates an immutable [IbanInfo] instance.
  const IbanInfo({
    required this.normalized,
    required this.formatted,
    required this.countryCode,
    required this.checkDigits,
    required this.bankCode,
    required this.accountNumber,
    this.bankName,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IbanInfo &&
          runtimeType == other.runtimeType &&
          normalized == other.normalized;

  @override
  int get hashCode => normalized.hashCode;

  @override
  String toString() =>
      'IbanInfo(formatted: $formatted, bankCode: $bankCode'
      '${bankName != null ? ', bankName: $bankName' : ''})';
}
