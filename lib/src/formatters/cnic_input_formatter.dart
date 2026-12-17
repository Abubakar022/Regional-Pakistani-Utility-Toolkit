import 'package:flutter/services.dart';

import '_cursor_helper.dart';

/// Cursor-safe [TextInputFormatter] that formats Pakistani CNIC input into
/// `XXXXX-XXXXXXX-X` (maximum 13 digits).
///
/// Handles pasted strings, mid-string edits, and backspacing across hyphens.
///
/// ```dart
/// TextField(
///   keyboardType: TextInputType.number,
///   inputFormatters: [CnicInputFormatter()],
/// )
/// ```
final class CnicInputFormatter extends TextInputFormatter {
  static final RegExp _digitPattern = RegExp(r'\d');

  /// Creates a [CnicInputFormatter].
  const CnicInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return applyMaskedFormat(
      oldValue: oldValue,
      newValue: newValue,
      allowedCharPattern: _digitPattern,
      maxLength: 13,
      formatRaw: _formatCnicDigits,
    );
  }

  static String _formatCnicDigits(String digits) {
    if (digits.length <= 5) return digits;
    if (digits.length <= 12) {
      return '${digits.substring(0, 5)}-${digits.substring(5)}';
    }
    return '${digits.substring(0, 5)}-${digits.substring(5, 12)}-'
        '${digits.substring(12)}';
  }
}
