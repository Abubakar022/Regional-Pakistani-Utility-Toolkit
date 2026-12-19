import 'package:flutter/services.dart';

/// Shared cursor-safe masked input helper for [TextInputFormatter]s.
///
/// Extracts significant characters, handles backspace across auto-inserted
/// separators so the cursor never gets stuck, applies [formatRaw], and maps
/// the cursor offset back to the formatted string.
TextEditingValue applyMaskedFormat({
  required TextEditingValue oldValue,
  required TextEditingValue newValue,
  required RegExp allowedCharPattern,
  required int maxLength,
  required String Function(String raw) formatRaw,
  String Function(String raw)? transformRaw,
}) {
  final oldRaw = _extractSignificant(oldValue.text, allowedCharPattern);
  var newRaw = _extractSignificant(newValue.text, allowedCharPattern);

  final cursorOffset = newValue.selection.extentOffset.clamp(
    0,
    newValue.text.length,
  );
  var rawCursorIndex = _countSignificantBefore(
    newValue.text,
    cursorOffset,
    allowedCharPattern,
  );

  // If the user backspaced a separator (raw content unchanged, text shortened by 1),
  // delete the preceding significant character so backspace never stalls.
  if (newValue.selection.isCollapsed &&
      oldValue.text.length - newValue.text.length == 1 &&
      newRaw == oldRaw &&
      rawCursorIndex > 0) {
    newRaw =
        newRaw.substring(0, rawCursorIndex - 1) +
        newRaw.substring(rawCursorIndex);
    rawCursorIndex -= 1;
  }

  if (transformRaw != null) {
    final preLen = newRaw.length;
    newRaw = transformRaw(newRaw);
    if (rawCursorIndex == preLen) {
      rawCursorIndex = newRaw.length;
    }
  }

  if (newRaw.length > maxLength) {
    newRaw = newRaw.substring(0, maxLength);
    if (rawCursorIndex > maxLength) {
      rawCursorIndex = maxLength;
    }
  }

  final formatted = formatRaw(newRaw);
  final mappedCursor = _mapRawIndexToFormattedOffset(
    formatted,
    rawCursorIndex,
    allowedCharPattern,
  );

  return TextEditingValue(
    text: formatted,
    selection: TextSelection.collapsed(offset: mappedCursor),
  );
}

String _extractSignificant(String text, RegExp pattern) {
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (pattern.hasMatch(ch)) {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

int _countSignificantBefore(String text, int offset, RegExp pattern) {
  var count = 0;
  final limit = offset.clamp(0, text.length);
  for (var i = 0; i < limit; i++) {
    if (pattern.hasMatch(text[i])) {
      count++;
    }
  }
  return count;
}

int _mapRawIndexToFormattedOffset(
  String formatted,
  int rawIndex,
  RegExp pattern,
) {
  if (rawIndex <= 0) return 0;
  var seen = 0;
  for (var i = 0; i < formatted.length; i++) {
    if (pattern.hasMatch(formatted[i])) {
      seen++;
      if (seen == rawIndex) {
        return i + 1;
      }
    }
  }
  return formatted.length;
}
