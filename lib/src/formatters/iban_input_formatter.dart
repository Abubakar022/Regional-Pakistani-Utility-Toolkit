import 'package:flutter/services.dart';

import '../validators/iban_validator.dart';
import '_cursor_helper.dart';

/// Cursor-safe [TextInputFormatter] that formats Pakistani IBANs into
/// uppercase 4-character groups (`PKXX XXXX XXXX XXXX XXXX XXXX`, max 24 chars).
///
/// ```dart
/// TextField(
///   textCapitalization: TextCapitalization.characters,
///   inputFormatters: [IbanInputFormatter()],
/// )
/// ```
final class IbanInputFormatter extends TextInputFormatter {
  static final RegExp _alnumPattern = RegExp(r'[A-Za-z0-9]');

  /// Creates an [IbanInputFormatter].
  const IbanInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return applyMaskedFormat(
      oldValue: oldValue,
      newValue: newValue,
      allowedCharPattern: _alnumPattern,
      maxLength: 24,
      transformRaw: (raw) => raw.toUpperCase(),
      formatRaw: IbanValidator.formatNormalized,
    );
  }
}
