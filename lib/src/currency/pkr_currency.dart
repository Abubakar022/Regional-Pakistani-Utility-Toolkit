/// Formats Pakistani Rupee (PKR) amounts using the South Asian numbering
/// system (Thousands, Lakhs, Crores, Arabs) without floating-point precision loss.
///
/// ```dart
/// PkrFormatter.format(150000);          // Rs. 1,50,000
/// PkrFormatter.format('12345678.50');   // Rs. 1,23,45,678.50
/// PkrFormatter.format(-500000);         // -Rs. 5,00,000
/// PkrFormatter.formatCompact(15000000); // Rs. 1.50 Crore
/// ```
abstract final class PkrFormatter {
  /// Formats [amount] (`int`, `BigInt`, `double`, or numeric `String`) using
  /// South Asian comma grouping (`XX,XX,XX,XXX`).
  ///
  /// - [symbol]: Currency prefix (defaults to `'Rs. '`).
  /// - [decimalDigits]: Number of decimal places to display (defaults to `2`).
  /// - [showDecimalsWhenZero]: When `false` (default), omits `.00` for whole
  ///   numbers.
  static String format(
    Object amount, {
    String symbol = 'Rs. ',
    int decimalDigits = 2,
    bool showDecimalsWhenZero = false,
  }) {
    final parsed = _parseAmount(amount, decimalDigits: decimalDigits);
    final grouped = _groupSouthAsian(parsed.integerPart);
    final sign = parsed.isNegative &&
            (parsed.integerPart != '0' ||
                parsed.fractionalPart != '0' * decimalDigits)
        ? '-'
        : '';

    final hasNonZeroFraction =
        parsed.fractionalPart.replaceAll('0', '').isNotEmpty;
    final showFraction =
        decimalDigits > 0 && (showDecimalsWhenZero || hasNonZeroFraction);

    final fractionSuffix = showFraction ? '.${parsed.fractionalPart}' : '';
    return '$sign$symbol$grouped$fractionSuffix';
  }

  /// Formats [amount] into a compact South Asian representation such as
  /// `Rs. 1.50 Lakh`, `Rs. 2.75 Crore`, or `Rs. 1.20 Arab`.
  static String formatCompact(
    Object amount, {
    String symbol = 'Rs. ',
    int decimalDigits = 2,
  }) {
    final parsed = _parseAmount(amount, decimalDigits: 2);
    final integerBig = BigInt.parse(parsed.integerPart);
    final sign = parsed.isNegative && integerBig > BigInt.zero ? '-' : '';

    final arab = BigInt.from(1000000000);
    final crore = BigInt.from(10000000);
    final lakh = BigInt.from(100000);
    final thousand = BigInt.from(1000);

    if (integerBig >= arab) {
      return '$sign$symbol${_divideToFixed(integerBig, arab, decimalDigits)} Arab';
    }
    if (integerBig >= crore) {
      return '$sign$symbol${_divideToFixed(integerBig, crore, decimalDigits)} Crore';
    }
    if (integerBig >= lakh) {
      return '$sign$symbol${_divideToFixed(integerBig, lakh, decimalDigits)} Lakh';
    }
    if (integerBig >= thousand) {
      return '$sign$symbol${_divideToFixed(integerBig, thousand, decimalDigits)} Thousand';
    }
    return '$sign$symbol${parsed.integerPart}';
  }

  static String _divideToFixed(BigInt value, BigInt divisor, int decimals) {
    final scale = BigInt.from(10).pow(decimals);
    final scaled = (value * scale + (divisor ~/ BigInt.two)) ~/ divisor;
    final whole = scaled ~/ scale;
    if (decimals == 0) return whole.toString();
    final frac = (scaled % scale).toString().padLeft(decimals, '0');
    return '$whole.$frac';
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

  static ({bool isNegative, String integerPart, String fractionalPart})
      _parseAmount(
    Object amount, {
    required int decimalDigits,
  }) {
    String raw;
    if (amount is int || amount is BigInt) {
      raw = amount.toString();
    } else if (amount is double) {
      if (!amount.isFinite) {
        throw ArgumentError.value(amount, 'amount', 'Must be a finite number.');
      }
      raw = amount.toStringAsFixed(decimalDigits);
    } else if (amount is String) {
      raw = amount.trim().replaceAll(',', '');
    } else {
      throw ArgumentError.value(
        amount,
        'amount',
        'Expected int, BigInt, double, or numeric String.',
      );
    }

    if (raw.isEmpty) {
      throw ArgumentError.value(amount, 'amount', 'Amount cannot be empty.');
    }

    var isNegative = false;
    if (raw.startsWith('-')) {
      isNegative = true;
      raw = raw.substring(1);
    } else if (raw.startsWith('+')) {
      raw = raw.substring(1);
    }

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(raw)) {
      throw ArgumentError.value(amount, 'amount', 'Invalid numeric format.');
    }

    final parts = raw.split('.');
    final intStr = parts[0].replaceFirst(RegExp(r'^0+(?=\d)'), '');
    var fracStr = parts.length > 1 ? parts[1] : '';

    if (decimalDigits <= 0) {
      return (
        isNegative: isNegative,
        integerPart: intStr.isEmpty ? '0' : intStr,
        fractionalPart: '',
      );
    }

    if (fracStr.length > decimalDigits) {
      fracStr = fracStr.substring(0, decimalDigits);
    } else {
      fracStr = fracStr.padRight(decimalDigits, '0');
    }

    return (
      isNegative: isNegative,
      integerPart: intStr.isEmpty ? '0' : intStr,
      fractionalPart: fracStr,
    );
  }
}
