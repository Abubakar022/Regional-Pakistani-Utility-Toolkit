import 'package:flutter/services.dart';

import '_cursor_helper.dart';

/// Display format mode for [PhoneInputFormatter].
enum PhoneInputFormatMode {
  /// Local dashed format `03XX-XXXXXXX` (11 digits).
  local,

  /// International spaced format `+92 3XX XXXXXXX` (12 digits including `92`).
  international,
}

/// Cursor-safe [TextInputFormatter] for Pakistani mobile phone numbers.
///
/// Supports both [PhoneInputFormatMode.local] (`03XX-XXXXXXX`) and
/// [PhoneInputFormatMode.international] (`+92 3XX XXXXXXX`), and normalizes
/// pasted numbers seamlessly.
///
/// ```dart
/// TextField(
///   keyboardType: TextInputType.phone,
///   inputFormatters: [PhoneInputFormatter()],
/// )
/// ```
final class PhoneInputFormatter extends TextInputFormatter {
  static final RegExp _digitPattern = RegExp(r'\d');

  /// Formatting mode for the input field.
  final PhoneInputFormatMode mode;

  /// Creates a [PhoneInputFormatter] with the given [mode].
  const PhoneInputFormatter({
    this.mode = PhoneInputFormatMode.local,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return applyMaskedFormat(
      oldValue: oldValue,
      newValue: newValue,
      allowedCharPattern: _digitPattern,
      maxLength: mode == PhoneInputFormatMode.local ? 11 : 12,
      transformRaw: _normalizeDigits,
      formatRaw: mode == PhoneInputFormatMode.local
          ? _formatLocal
          : _formatInternational,
    );
  }

  String _normalizeDigits(String digits) {
    if (digits.isEmpty) return digits;
    if (mode == PhoneInputFormatMode.local) {
      if (digits.startsWith('0092') && digits.length > 4) {
        return '0${digits.substring(4)}';
      }
      if (digits.startsWith('92') && digits.length > 2) {
        return '0${digits.substring(2)}';
      }
      if (digits.startsWith('3')) {
        return '0$digits';
      }
      return digits;
    } else {
      if (digits.startsWith('0092') && digits.length > 4) {
        return '92${digits.substring(4)}';
      }
      if (digits.startsWith('03')) {
        return '92${digits.substring(1)}';
      }
      if (digits.startsWith('3')) {
        return '92$digits';
      }
      return digits;
    }
  }

  static String _formatLocal(String digits) {
    if (digits.length <= 4) return digits;
    return '${digits.substring(0, 4)}-${digits.substring(4)}';
  }

  static String _formatInternational(String digits) {
    if (digits.isEmpty) return '';
    if (digits.length <= 2) return '+$digits';
    if (digits.length <= 5) {
      return '+${digits.substring(0, 2)} ${digits.substring(2)}';
    }
    return '+${digits.substring(0, 2)} ${digits.substring(2, 5)} '
        '${digits.substring(5)}';
  }
}
