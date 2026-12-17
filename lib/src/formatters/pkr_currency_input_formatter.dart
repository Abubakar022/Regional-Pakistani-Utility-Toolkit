import 'package:flutter/services.dart';

/// Cursor-safe [TextInputFormatter] for Pakistani Rupee (PKR) amounts using
/// South Asian Lakhs/Crores comma grouping (`1,23,45,678.50`).
///
/// ```dart
/// TextField(
///   keyboardType: const TextInputType.numberWithOptions(decimal: true),
///   inputFormatters: [PkrCurrencyInputFormatter()],
/// )
/// ```
final class PkrCurrencyInputFormatter extends TextInputFormatter {
  /// Optional currency prefix such as `'Rs. '` or `'PKR '`. Defaults to empty.
  final String symbol;

  /// Whether decimal input (Paisa) is allowed. Defaults to `true`.
  final bool allowDecimals;

  /// Maximum number of decimal digits allowed when [allowDecimals] is `true`.
  final int maxDecimalDigits;

  /// Maximum number of integer digits allowed (defaults to `12`, i.e. 999 Arab).
  final int maxIntegerDigits;

  /// Creates a [PkrCurrencyInputFormatter].
  const PkrCurrencyInputFormatter({
    this.symbol = '',
    this.allowDecimals = true,
    this.maxDecimalDigits = 2,
    this.maxIntegerDigits = 12,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    final cursorOffset = newValue.selection.extentOffset.clamp(0, text.length);

    // Count significant characters (digits and first dot) before cursor.
    var sigBeforeCursor = 0;
    var seenDotBeforeCursor = false;
    for (var i = 0; i < cursorOffset; i++) {
      final ch = text[i];
      if (_isDigit(ch)) {
        sigBeforeCursor++;
      } else if (allowDecimals && ch == '.' && !seenDotBeforeCursor) {
        seenDotBeforeCursor = true;
        sigBeforeCursor++;
      }
    }

    // Extract clean numeric string (digits and optional single decimal point).
    final cleanBuffer = StringBuffer();
    var hasDot = false;
    var intCount = 0;
    var decCount = 0;

    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (_isDigit(ch)) {
        if (!hasDot) {
          if (intCount < maxIntegerDigits) {
            cleanBuffer.write(ch);
            intCount++;
          }
        } else if (decCount < maxDecimalDigits) {
          cleanBuffer.write(ch);
          decCount++;
        }
      } else if (allowDecimals && ch == '.' && !hasDot) {
        if (cleanBuffer.isEmpty) {
          cleanBuffer.write('0');
          intCount = 1;
          sigBeforeCursor++;
        }
        cleanBuffer.write('.');
        hasDot = true;
      }
    }

    final clean = cleanBuffer.toString();
    if (clean.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final parts = clean.split('.');
    var intPart = parts[0].replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (intPart.isEmpty) intPart = '0';

    final grouped = _groupSouthAsian(intPart);
    final formatted = StringBuffer()
      ..write(symbol)
      ..write(grouped);
    if (hasDot) {
      formatted
        ..write('.')
        ..write(parts.length > 1 ? parts[1] : '');
    }

    final resultText = formatted.toString();
    final mappedCursor = _mapCursor(resultText, sigBeforeCursor);

    return TextEditingValue(
      text: resultText,
      selection: TextSelection.collapsed(offset: mappedCursor),
    );
  }

  int _mapCursor(String formatted, int sigCount) {
    if (sigCount <= 0) return symbol.length;
    var seen = 0;
    for (var i = symbol.length; i < formatted.length; i++) {
      final ch = formatted[i];
      if (_isDigit(ch) || ch == '.') {
        seen++;
        if (seen == sigCount) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }

  static bool _isDigit(String ch) {
    final code = ch.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  static String _groupSouthAsian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (remaining.length > 2) {
      groups.add(remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      groups.add(remaining);
    }
    return '${groups.reversed.join(',')},$lastThree';
  }
}
