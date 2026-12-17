import 'package:flutter_test/flutter_test.dart';
import 'package:pak_core_utils/pak_core_utils.dart';

void main() {
  group('PkrFormatter', () {
    test('formats South Asian Lakhs, Crores, and Arabs accurately', () {
      expect(PkrFormatter.format(0), 'Rs. 0');
      expect(PkrFormatter.format(0, showDecimalsWhenZero: true), 'Rs. 0.00');
      expect(PkrFormatter.format(999), 'Rs. 999');
      expect(PkrFormatter.format(1000), 'Rs. 1,000');
      expect(PkrFormatter.format(100000), 'Rs. 1,00,000');
      expect(PkrFormatter.format(10000000), 'Rs. 1,00,00,000');
      expect(
        PkrFormatter.format('999999999999.99'),
        'Rs. 9,99,99,99,99,999.99',
      );
      expect(PkrFormatter.format(-500000), '-Rs. 5,00,000');
      expect(PkrFormatter.format('-0.50'), '-Rs. 0.50');
      expect(PkrFormatter.format('+1500'), 'Rs. 1,500');
      expect(PkrFormatter.format(1500, decimalDigits: 0), 'Rs. 1,500');
      expect(PkrFormatter.format('10.1234', decimalDigits: 2), 'Rs. 10.12');
      expect(PkrFormatter.format(-0), 'Rs. 0');
      expect(PkrFormatter.format(1234.5, symbol: 'PKR '), 'PKR 1,234.50');
      expect(
        PkrFormatter.format(BigInt.parse('123456789012'), symbol: ''),
        '1,23,45,67,89,012',
      );
    });

    test('formats compact amounts', () {
      expect(PkrFormatter.formatCompact(500), 'Rs. 500');
      expect(PkrFormatter.formatCompact(2500), 'Rs. 2.50 Thousand');
      expect(PkrFormatter.formatCompact(150000), 'Rs. 1.50 Lakh');
      expect(PkrFormatter.formatCompact(15000000), 'Rs. 1.50 Crore');
      expect(PkrFormatter.formatCompact(2500000000), 'Rs. 2.50 Arab');
      expect(PkrFormatter.formatCompact(-150000), '-Rs. 1.50 Lakh');
    });

    test('throws ArgumentError on invalid PkrFormatter inputs', () {
      expect(() => PkrFormatter.format(''), throwsArgumentError);
      expect(() => PkrFormatter.format('abc'), throwsArgumentError);
      expect(() => PkrFormatter.format(double.nan), throwsArgumentError);
      expect(() => PkrFormatter.format(Object()), throwsArgumentError);
    });
  });

  group('PkrToWords', () {
    test('converts zero, single rupee, and basic integers in English', () {
      expect(PkrToWords.convert(0), 'Zero Rupees Only');
      expect(
        PkrToWords.convert(0, includeOnlySuffix: false),
        'Zero Rupees',
      );
      expect(PkrToWords.convert(1), 'One Rupee Only');
      expect(PkrToWords.convert(19), 'Nineteen Rupees Only');
      expect(PkrToWords.convert(42), 'Forty-Two Rupees Only');
      expect(
        PkrToWords.convert(105),
        'One Hundred Five Rupees Only',
      );
      expect(
        PkrToWords.convert(150000),
        'One Lakh Fifty Thousand Rupees Only',
      );
      expect(
        PkrToWords.convert(12345678),
        'One Crore Twenty-Three Lakh Forty-Five Thousand Six Hundred Seventy-Eight Rupees Only',
      );
    });

    test('converts up to 99 Arab and 999,999,999,999 without precision loss',
        () {
      expect(
        PkrToWords.convert('99000000000'),
        'Ninety-Nine Arab Rupees Only',
      );
      expect(
        PkrToWords.convert('999999999999'),
        'Nine Hundred Ninety-Nine Arab Ninety-Nine Crore Ninety-Nine Lakh '
        'Ninety-Nine Thousand Nine Hundred Ninety-Nine Rupees Only',
      );
      expect(
        PkrToWords.convert(BigInt.parse('10000000000')),
        'Ten Arab Rupees Only',
      );
    });

    test('handles Paisa decimals, rounding, and negative values in English', () {
      expect(
        PkrToWords.convert('1250.50'),
        'One Thousand Two Hundred Fifty Rupees and Fifty Paisa Only',
      );
      expect(
        PkrToWords.convert(1250.5),
        'One Thousand Two Hundred Fifty Rupees and Fifty Paisa Only',
      );
      expect(
        PkrToWords.convert('+1500'),
        'One Thousand Five Hundred Rupees Only',
      );
      expect(
        PkrToWords.convert('0.75'),
        'Seventy-Five Paisa Only',
      );
      expect(
        PkrToWords.convert('1.5'),
        'One Rupee and Fifty Paisa Only',
      );
      expect(
        PkrToWords.convert('99.996'),
        'One Hundred Rupees Only',
      );
      expect(
        PkrToWords.convert('-500.25'),
        'Negative Five Hundred Rupees and Twenty-Five Paisa Only',
      );
      expect(PkrToWords.convert('-0.00'), 'Zero Rupees Only');
    });

    test('converts numbers in Roman Urdu accurately', () {
      expect(
        PkrToWords.convert(0, language: PkrWordLanguage.romanUrdu),
        'Sifar Rupay Sirf',
      );
      expect(
        PkrToWords.convert(1, language: PkrWordLanguage.romanUrdu),
        'Ek Rupya Sirf',
      );
      expect(
        PkrToWords.convert(150000, language: PkrWordLanguage.romanUrdu),
        'Ek Lakh Pachaas Hazaar Rupay Sirf',
      );
      expect(
        PkrToWords.convert('1250.50', language: PkrWordLanguage.romanUrdu),
        'Ek Hazaar Do Sau Pachaas Rupay aur Pachaas Paisay Sirf',
      );
      expect(
        PkrToWords.convert('0.01', language: PkrWordLanguage.romanUrdu),
        'Ek Paisa Sirf',
      );
      expect(
        PkrToWords.convert(-99, language: PkrWordLanguage.romanUrdu),
        'Manfi Ninaanway Rupay Sirf',
      );
    });

    test('tryConvert returns structured errors without throwing', () {
      expect(
        PkrToWords.tryConvert('1000000000000').errorCode,
        'AMOUNT_OUT_OF_RANGE',
      );
      expect(PkrToWords.tryConvert('').errorCode, 'AMOUNT_EMPTY');
      expect(
        PkrToWords.tryConvert('invalid').errorCode,
        'AMOUNT_INVALID_FORMAT',
      );
      expect(
        PkrToWords.tryConvert(double.infinity).errorCode,
        'AMOUNT_NOT_FINITE',
      );
      expect(
        PkrToWords.tryConvert(Object()).errorCode,
        'AMOUNT_INVALID_TYPE',
      );
      expect(() => PkrToWords.convert('bad'), throwsArgumentError);
    });
  });
}
