import '../models/validation_result.dart';

/// Output language for [PkrToWords].
enum PkrWordLanguage {
  /// South Asian English (e.g. `"One Lakh Fifty Thousand Rupees Only"`).
  english,

  /// Roman Urdu (e.g. `"Ek Lakh Pachaas Hazaar Rupay Sirf"`).
  romanUrdu,
}

/// Converts Pakistani Rupee (PKR) amounts into exact words in both English and
/// Roman Urdu using the South Asian numbering system (Units, Hundreds,
/// Thousands, Lakhs, Crores, Arabs).
///
/// Supports values up to `999,999,999,999.99` (999 Arab / 99+ Arab), negative
/// numbers, zero, and Paisa decimals without floating-point precision loss.
///
/// ```dart
/// PkrToWords.convert(150000);
/// // "One Lakh Fifty Thousand Rupees Only"
///
/// PkrToWords.convert(150000, language: PkrWordLanguage.romanUrdu);
/// // "Ek Lakh Pachaas Hazaar Rupay Sirf"
///
/// PkrToWords.convert('1250.50');
/// // "One Thousand Two Hundred Fifty Rupees and Fifty Paisa Only"
/// ```
abstract final class PkrToWords {
  static final BigInt _maxSupported = BigInt.parse('999999999999');

  static const List<String> _enUnits = [
    'Zero',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  static const List<String> _enTens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  static const List<String> _urNumbers = [
    'Sifar',
    'Ek',
    'Do',
    'Teen',
    'Chaar',
    'Paanch',
    'Chhe',
    'Saat',
    'Aath',
    'Nau',
    'Das',
    'Gyarah',
    'Barah',
    'Terah',
    'Chaudah',
    'Pandrah',
    'Solah',
    'Satrah',
    'Atharah',
    'Unnees',
    'Bees',
    'Ikkees',
    'Baees',
    'Taees',
    'Chaubees',
    'Pachchees',
    'Chhabbees',
    'Sattaees',
    'Atthaees',
    'Untees',
    'Tees',
    'Ikattees',
    'Battees',
    'Taintees',
    'Chauntees',
    'Paintees',
    'Chhattees',
    'Saintees',
    'Artees',
    'Untaalees',
    'Chaalees',
    'Iktaalees',
    'Bayaalees',
    'Taintaalees',
    'Chavaalees',
    'Paintaalees',
    'Chhayaalees',
    'Saintaalees',
    'Artaalees',
    'Unchaas',
    'Pachaas',
    'Ikaawan',
    'Baawan',
    'Tirpan',
    'Chauwan',
    'Pachpan',
    'Chhappan',
    'Sattaawan',
    'Atthaawan',
    'Unsath',
    'Saath',
    'Iksath',
    'Baasath',
    'Tirsath',
    'Chaunsath',
    'Painsath',
    'Chhiyasath',
    'Sarsath',
    'Arsath',
    'Unhattar',
    'Sattar',
    'Ikhattar',
    'Bahattar',
    'Tihattar',
    'Chauhattar',
    'Pachhattar',
    'Chhihattar',
    'Satattar',
    'Athattar',
    'Unassi',
    'Assi',
    'Ikaasi',
    'Bayaasi',
    'Tiraasi',
    'Chauraasi',
    'Pachaasi',
    'Chhiyaasi',
    'Sattaasi',
    'Atthaasi',
    'Nawaasi',
    'Nawway',
    'Ikaanway',
    'Baanway',
    'Tiraanway',
    'Chauraanway',
    'Pachaanway',
    'Chhiyaanway',
    'Sattaanway',
    'Atthaanway',
    'Ninaanway',
  ];

  /// Safely converts [amount] (`int`, `BigInt`, `double`, or numeric `String`)
  /// into words, returning a [ValidationResult] instead of throwing on invalid
  /// or out-of-range inputs.
  static ValidationResult<String> tryConvert(
    Object amount, {
    PkrWordLanguage language = PkrWordLanguage.english,
    bool includeOnlySuffix = true,
  }) {
    final parsed = _parseAmount(amount);
    if (!parsed.isValid) {
      return ValidationResult.invalid(
        parsed.errorMessage,
        errorCode: parsed.errorCode,
      );
    }

    final data = parsed.data!;
    if (data.rupees > _maxSupported) {
      return const ValidationResult.invalid(
        'Amount exceeds maximum supported limit of 999,999,999,999.',
        errorCode: 'AMOUNT_OUT_OF_RANGE',
      );
    }

    final words = _formatWords(
      rupees: data.rupees,
      paisa: data.paisa,
      isNegative: data.isNegative,
      language: language,
      includeOnlySuffix: includeOnlySuffix,
    );

    return ValidationResult.valid(words);
  }

  /// Converts [amount] (`int`, `BigInt`, `double`, or numeric `String`) into
  /// PKR words.
  ///
  /// Throws an [ArgumentError] if [amount] is invalid or exceeds
  /// `999,999,999,999`. Use [tryConvert] for non-throwing validation.
  static String convert(
    Object amount, {
    PkrWordLanguage language = PkrWordLanguage.english,
    bool includeOnlySuffix = true,
  }) {
    final result = tryConvert(
      amount,
      language: language,
      includeOnlySuffix: includeOnlySuffix,
    );
    if (!result.isValid) {
      throw ArgumentError(result.errorMessage);
    }
    return result.data!;
  }

  static String _formatWords({
    required BigInt rupees,
    required int paisa,
    required bool isNegative,
    required PkrWordLanguage language,
    required bool includeOnlySuffix,
  }) {
    final isZero = rupees == BigInt.zero && paisa == 0;
    final parts = <String>[];

    if (isNegative && !isZero) {
      parts.add(language == PkrWordLanguage.english ? 'Negative' : 'Manfi');
    }

    if (isZero) {
      if (language == PkrWordLanguage.english) {
        parts.add('Zero Rupees');
      } else {
        parts.add('Sifar Rupay');
      }
      if (includeOnlySuffix) {
        parts.add(language == PkrWordLanguage.english ? 'Only' : 'Sirf');
      }
      return parts.join(' ');
    }

    if (rupees > BigInt.zero) {
      final rupeeWords = _convertInteger(rupees, language);
      final currencyWord = language == PkrWordLanguage.english
          ? (rupees == BigInt.one ? 'Rupee' : 'Rupees')
          : (rupees == BigInt.one ? 'Rupya' : 'Rupay');
      parts.add('$rupeeWords $currencyWord');
    }

    if (paisa > 0) {
      if (rupees > BigInt.zero) {
        parts.add(language == PkrWordLanguage.english ? 'and' : 'aur');
      }
      final paisaWords = _convertUnderThousand(paisa, language);
      final paisaUnit = language == PkrWordLanguage.english
          ? 'Paisa'
          : (paisa == 1 ? 'Paisa' : 'Paisay');
      parts.add('$paisaWords $paisaUnit');
    }

    if (includeOnlySuffix) {
      parts.add(language == PkrWordLanguage.english ? 'Only' : 'Sirf');
    }

    return parts.join(' ');
  }

  static String _convertInteger(BigInt value, PkrWordLanguage language) {
    if (value == BigInt.zero) {
      return language == PkrWordLanguage.english ? 'Zero' : 'Sifar';
    }

    final segments = <String>[];
    var remaining = value;

    final arab = remaining ~/ BigInt.from(1000000000);
    remaining %= BigInt.from(1000000000);
    if (arab > BigInt.zero) {
      segments.add('${_convertUnderThousand(arab.toInt(), language)} Arab');
    }

    final crore = remaining ~/ BigInt.from(10000000);
    remaining %= BigInt.from(10000000);
    if (crore > BigInt.zero) {
      segments.add('${_convertUnderHundred(crore.toInt(), language)} Crore');
    }

    final lakh = remaining ~/ BigInt.from(100000);
    remaining %= BigInt.from(100000);
    if (lakh > BigInt.zero) {
      segments.add('${_convertUnderHundred(lakh.toInt(), language)} Lakh');
    }

    final thousand = remaining ~/ BigInt.from(1000);
    remaining %= BigInt.from(1000);
    if (thousand > BigInt.zero) {
      final unit = language == PkrWordLanguage.english ? 'Thousand' : 'Hazaar';
      segments.add('${_convertUnderHundred(thousand.toInt(), language)} $unit');
    }

    if (remaining > BigInt.zero) {
      segments.add(_convertUnderThousand(remaining.toInt(), language));
    }

    return segments.join(' ');
  }

  static String _convertUnderThousand(int n, PkrWordLanguage language) {
    final hundreds = n ~/ 100;
    final rest = n % 100;
    final parts = <String>[];

    if (hundreds > 0) {
      final unit = language == PkrWordLanguage.english ? 'Hundred' : 'Sau';
      parts.add('${_convertUnderHundred(hundreds, language)} $unit');
    }
    if (rest > 0) {
      parts.add(_convertUnderHundred(rest, language));
    }
    return parts.join(' ');
  }

  static String _convertUnderHundred(int n, PkrWordLanguage language) {
    if (language == PkrWordLanguage.romanUrdu) {
      return _urNumbers[n];
    }
    if (n < 20) return _enUnits[n];
    final tens = n ~/ 10;
    final ones = n % 10;
    return ones == 0 ? _enTens[tens] : '${_enTens[tens]}-${_enUnits[ones]}';
  }

  static ValidationResult<({bool isNegative, BigInt rupees, int paisa})>
      _parseAmount(Object amount) {
    String raw;
    if (amount is int || amount is BigInt) {
      raw = amount.toString();
    } else if (amount is double) {
      if (!amount.isFinite) {
        return const ValidationResult.invalid(
          'Amount must be a finite number.',
          errorCode: 'AMOUNT_NOT_FINITE',
        );
      }
      raw = amount.toStringAsFixed(2);
    } else if (amount is String) {
      raw = amount.trim().replaceAll(',', '');
    } else {
      return const ValidationResult.invalid(
        'Amount must be int, BigInt, double, or numeric String.',
        errorCode: 'AMOUNT_INVALID_TYPE',
      );
    }

    if (raw.isEmpty) {
      return const ValidationResult.invalid(
        'Amount cannot be empty.',
        errorCode: 'AMOUNT_EMPTY',
      );
    }

    var isNegative = false;
    if (raw.startsWith('-')) {
      isNegative = true;
      raw = raw.substring(1);
    } else if (raw.startsWith('+')) {
      raw = raw.substring(1);
    }

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(raw)) {
      return const ValidationResult.invalid(
        'Invalid numeric amount format.',
        errorCode: 'AMOUNT_INVALID_FORMAT',
      );
    }

    final parts = raw.split('.');
    var rupees = BigInt.parse(parts[0]);
    var paisa = 0;

    if (parts.length > 1) {
      final frac = parts[1];
      if (frac.length == 1) {
        paisa = int.parse(frac) * 10;
      } else if (frac.length == 2) {
        paisa = int.parse(frac);
      } else {
        // Round half-up using exact integer digits without floating-point math.
        final basePaisa = int.parse(frac.substring(0, 2));
        final thirdDigit = int.parse(frac[2]);
        paisa = thirdDigit >= 5 ? basePaisa + 1 : basePaisa;
        if (paisa == 100) {
          rupees += BigInt.one;
          paisa = 0;
        }
      }
    }

    return ValidationResult.valid((
      isNegative: isNegative,
      rupees: rupees,
      paisa: paisa,
    ));
  }
}
