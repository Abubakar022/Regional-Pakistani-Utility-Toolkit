// ignore_for_file: avoid_print
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pak_core_utils/pak_core_utils.dart';

/// Stress & fuzz verification script simulating real-world user input
/// (random typing, emojis, SQL/HTML junk, boundary numbers, cursor jumps,
/// and rapid backspaces) to ensure `pak_core_utils` never crashes in production.
void main() {
  test(
    'Full output showcase & 5,000-iteration crash-resistance stress test',
    () {
      print('=== pak_core_utils Full Output & Stress Verification ===');

      // 1. Real-world sample outputs
      final cnic = CnicValidator.validate('35202-1234567-1');
      final phone = PhoneValidator.validate('+92 300 1234567');
      final iban = IbanValidator.validate('PK36 SCBL 0000 0011 2345 6702');
      final ntn = NtnValidator.validate('1234567-8');
      final postal = PostalCodeValidator.validate('54000');
      final formattedPkr = PkrFormatter.format('999999999999.99');
      final wordsEn = PkrToWords.convert('12345678.50');
      final wordsUr = PkrToWords.convert(
        '12345678.50',
        language: PkrWordLanguage.romanUrdu,
      );

      print('CNIC   : ${cnic.data}');
      print('Phone  : ${phone.data}');
      print('IBAN   : ${iban.data}');
      print('NTN    : ${ntn.data}');
      print('Postal : ${postal.data}');
      print('PKR    : $formattedPkr');
      print('WordsEN: $wordsEn');
      print('WordsUR: $wordsUr');

      expect(cnic.isValid, isTrue);
      expect(phone.isValid, isTrue);
      expect(iban.isValid, isTrue);
      expect(ntn.isValid, isTrue);
      expect(postal.isValid, isTrue);

      // 2. Adversarial & fuzz inputs across all validators and formatters
      const adversarial = [
        '',
        ' ',
        '\n\t',
        'abc',
        '🇵🇰📱💰',
        '---',
        '+++92---300',
        '00000-0000000-0',
        '999999999999999999999999999999',
        '-999999999999.99',
        '0.00',
        '-0.00',
        'NaN',
        'Infinity',
        'PK0000000000000000000000',
        '<script>alert(1)</script>',
        'null',
      ];

      const cnicFmt = CnicInputFormatter();
      const phoneLocalFmt = PhoneInputFormatter();
      const phoneIntlFmt = PhoneInputFormatter(
        mode: PhoneInputFormatMode.international,
      );
      const ibanFmt = IbanInputFormatter();
      const pkrFmt = PkrCurrencyInputFormatter(symbol: 'Rs. ');

      for (final input in adversarial) {
        expect(() => CnicValidator.validate(input), returnsNormally);
        expect(() => PhoneValidator.validate(input), returnsNormally);
        expect(() => TelecomDetector.detect(input), returnsNormally);
        expect(() => IbanValidator.validate(input), returnsNormally);
        expect(() => NtnValidator.validate(input), returnsNormally);
        expect(() => PostalCodeValidator.validate(input), returnsNormally);
        expect(() => PkrToWords.tryConvert(input), returnsNormally);

        final newVal = TextEditingValue(
          text: input,
          selection: TextSelection.collapsed(offset: input.length),
        );
        for (final fmt in [
          cnicFmt,
          phoneLocalFmt,
          phoneIntlFmt,
          ibanFmt,
          pkrFmt,
        ]) {
          final res = fmt.formatEditUpdate(TextEditingValue.empty, newVal);
          expect(
            res.selection.baseOffset,
            inInclusiveRange(0, res.text.length),
          );
        }
      }

      // 3. 5,000 randomized fuzz edits (typing, pasting, mid-string cursor, backspace)
      final rng = Random(42);
      const alphabet = '0123456789abcdefghijklmnopqrstuvwxyzPK-+ .🇵🇰';
      var prevCnic = TextEditingValue.empty;
      var prevPhone = TextEditingValue.empty;
      var prevIban = TextEditingValue.empty;
      var prevPkr = TextEditingValue.empty;

      for (var i = 0; i < 5000; i++) {
        final len = rng.nextInt(30);
        final randomText = List.generate(
          len,
          (_) => alphabet[rng.nextInt(alphabet.length)],
        ).join();
        final cursor = len == 0 ? 0 : rng.nextInt(len + 1);
        final candidate = TextEditingValue(
          text: randomText,
          selection: TextSelection.collapsed(offset: cursor),
        );

        prevCnic = cnicFmt.formatEditUpdate(prevCnic, candidate);
        prevPhone = phoneLocalFmt.formatEditUpdate(prevPhone, candidate);
        prevIban = ibanFmt.formatEditUpdate(prevIban, candidate);
        prevPkr = pkrFmt.formatEditUpdate(prevPkr, candidate);

        expect(
          prevCnic.selection.baseOffset,
          inInclusiveRange(0, prevCnic.text.length),
        );
        expect(
          prevPhone.selection.baseOffset,
          inInclusiveRange(0, prevPhone.text.length),
        );
        expect(
          prevIban.selection.baseOffset,
          inInclusiveRange(0, prevIban.text.length),
        );
        expect(
          prevPkr.selection.baseOffset,
          inInclusiveRange(0, prevPkr.text.length),
        );

        CnicValidator.validate(randomText);
        PhoneValidator.validate(randomText);
        IbanValidator.validate(randomText);
        NtnValidator.validate(randomText);
        PostalCodeValidator.validate(randomText);
        PkrToWords.tryConvert(randomText);
      }

      print(
        'All 5,000 fuzz & adversarial iterations completed with 0 crashes!',
      );
    },
  );
}
