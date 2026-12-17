import '../models/iban_info.dart';
import '../models/validation_result.dart';

/// Validates Pakistani IBANs (International Bank Account Numbers) using the
/// official ISO 13616 MOD-97-10 checksum algorithm and extracts bank metadata.
///
/// Pakistani IBANs are 24 characters long (`PKXX XXXX XXXX XXXX XXXX XXXX`).
///
/// ```dart
/// final result = IbanValidator.validate('PK36 SCBL 0000 0011 2345 6702');
/// if (result.isValid) {
///   print(result.data!.bankCode); // SCBL
///   print(result.data!.bankName); // Standard Chartered Bank (Pakistan)
/// }
/// ```
abstract final class IbanValidator {
  static final RegExp _pkIbanPattern =
      RegExp(r'^PK\d{2}[A-Z]{4}[A-Z0-9]{16}$');

  /// Mapping of 4-letter Pakistani IBAN bank codes to institution names.
  static const Map<String, String> knownBanks = {
    'ABPA': 'Allied Bank Limited (ABL)',
    'ALFH': 'Bank Alfalah Limited',
    'ASCM': 'Askari Bank Limited',
    'BAHL': 'Bank Al Habib Limited',
    'BKIP': 'BankIslami Pakistan Limited',
    'BOPK': 'The Bank of Punjab (BOP)',
    'CITI': 'Citibank N.A. Pakistan',
    'DEUT': 'Deutsche Bank AG Pakistan',
    'DUIB': 'Dubai Islamic Bank Pakistan',
    'EASY': 'Easypaisa Bank (Telenor Microfinance Bank)',
    'FAYS': 'Faysal Bank Limited',
    'HABB': 'Habib Bank Limited (HBL)',
    'ICBC': 'Industrial and Commercial Bank of China (ICBC)',
    'JAZZ': 'JazzCash (Mobilink Microfinance Bank)',
    'JSBL': 'JS Bank Limited',
    'KHYB': 'The Bank of Khyber',
    'MEZN': 'Meezan Bank Limited',
    'MPBL': 'Habib Metropolitan Bank',
    'MUCB': 'MCB Bank Limited',
    'NAYA': 'NayaPay',
    'NBPA': 'National Bank of Pakistan (NBP)',
    'NIBP': 'MCB Islamic Bank',
    'SADA': 'SadaPay',
    'SAUD': 'Samba Bank Limited',
    'SCBL': 'Standard Chartered Bank (Pakistan)',
    'SILK': 'Silkbank Limited',
    'SIND': 'Sindh Bank Limited',
    'SONI': 'Soneri Bank Limited',
    'SUMB': 'Bank Makramah (Summit Bank)',
    'UNIL': 'United Bank Limited (UBL)',
  };

  /// Validates [input] against Pakistani IBAN structure and ISO 13616 MOD-97-10.
  ///
  /// Accepts spaced or unspaced strings in any letter case. Never throws.
  static ValidationResult<IbanInfo> validate(String input) {
    final normalized = input.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    if (normalized.isEmpty) {
      return const ValidationResult.invalid(
        'IBAN cannot be empty.',
        errorCode: 'IBAN_EMPTY',
      );
    }

    if (!normalized.startsWith('PK')) {
      return const ValidationResult.invalid(
        'Pakistani IBAN must start with country code "PK".',
        errorCode: 'IBAN_INVALID_COUNTRY',
      );
    }

    if (normalized.length != 24) {
      return const ValidationResult.invalid(
        'Pakistani IBAN must be exactly 24 characters long.',
        errorCode: 'IBAN_INVALID_LENGTH',
      );
    }

    if (!_pkIbanPattern.hasMatch(normalized)) {
      return const ValidationResult.invalid(
        'Pakistani IBAN must match PK + 2 check digits + 4-letter bank code + '
        '16-character account number.',
        errorCode: 'IBAN_INVALID_FORMAT',
      );
    }

    if (!_passesMod97(normalized)) {
      return const ValidationResult.invalid(
        'IBAN failed ISO 13616 MOD-97-10 checksum verification.',
        errorCode: 'IBAN_INVALID_CHECKSUM',
      );
    }

    final checkDigits = normalized.substring(2, 4);
    final bankCode = normalized.substring(4, 8);
    final accountNumber = normalized.substring(8);

    return ValidationResult.valid(
      IbanInfo(
        normalized: normalized,
        formatted: formatNormalized(normalized),
        countryCode: 'PK',
        checkDigits: checkDigits,
        bankCode: bankCode,
        bankName: knownBanks[bankCode],
        accountNumber: accountNumber,
      ),
    );
  }

  /// Returns `true` if [input] is a valid Pakistani IBAN.
  static bool isValid(String input) => validate(input).isValid;

  /// Formats a valid IBAN [input] into 4-character groups separated by spaces,
  /// or returns `null` if [input] is invalid.
  static String? format(String input) => validate(input).data?.formatted;

  /// Returns the 4-letter bank code for a valid IBAN [input], or `null`.
  static String? extractBankCode(String input) =>
      validate(input).data?.bankCode;

  /// Looks up the bank name for a 4-letter [bankCode], or returns `null`.
  static String? bankNameForCode(String bankCode) =>
      knownBanks[bankCode.trim().toUpperCase()];

  /// Groups a 24-character [normalized] IBAN into 4-character space-separated
  /// blocks.
  static String formatNormalized(String normalized) {
    final buffer = StringBuffer();
    for (var i = 0; i < normalized.length; i += 4) {
      if (i > 0) buffer.write(' ');
      final end = (i + 4 <= normalized.length) ? i + 4 : normalized.length;
      buffer.write(normalized.substring(i, end));
    }
    return buffer.toString();
  }

  static bool _passesMod97(String iban) {
    final rearranged = iban.substring(4) + iban.substring(0, 4);
    var remainder = 0;
    for (var i = 0; i < rearranged.length; i++) {
      final codeUnit = rearranged.codeUnitAt(i);
      if (codeUnit >= 48 && codeUnit <= 57) {
        remainder = (remainder * 10 + (codeUnit - 48)) % 97;
      } else {
        // A-Z -> 10-35 (two decimal digits)
        final value = codeUnit - 55;
        remainder = (remainder * 100 + value) % 97;
      }
    }
    return remainder == 1;
  }
}
