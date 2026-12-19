import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pak_core_utils/pak_core_utils.dart';

TextEditingValue _val(String text, [int? offset]) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: offset ?? text.length),
);

void main() {
  group('CnicInputFormatter', () {
    const formatter = CnicInputFormatter();

    test('formats partial 6-to-12 digit CNIC and pasted 13-digit CNIC', () {
      final partial = formatter.formatEditUpdate(_val(''), _val('3520212345'));
      expect(partial.text, '35202-12345');

      final res = formatter.formatEditUpdate(
        _val(''),
        _val('3520212345671999'),
      );
      expect(res.text, '35202-1234567-1');
      expect(res.selection.baseOffset, 15);
    });

    test('preserves cursor on mid-string edit', () {
      // Old: 35202-1234567-1
      // Insert '9' after '352': 352902-1234567-1 (cursor at 4)
      final oldVal = _val('35202-1234567-1', 3);
      final newVal = _val('352902-1234567-1', 4);
      final res = formatter.formatEditUpdate(oldVal, newVal);
      expect(res.text, '35290-2123456-7');
      expect(res.selection.baseOffset, 4);
    });

    test(
      'deletes preceding digit when backspacing over auto-inserted hyphen',
      () {
        // User had '35202-' (cursor at 6) and pressed backspace -> '35202' (cursor at 5)
        final oldVal = _val('35202-', 6);
        final newVal = _val('35202', 5);
        final res = formatter.formatEditUpdate(oldVal, newVal);
        expect(res.text, '3520');
        expect(res.selection.baseOffset, 4);
      },
    );
  });

  group('PhoneInputFormatter', () {
    test(
      'formats local mode and normalizes pasted +92, 0092, and 3 numbers',
      () {
        const formatter = PhoneInputFormatter();
        final res = formatter.formatEditUpdate(_val(''), _val('+923001234567'));
        expect(res.text, '0300-1234567');
        expect(res.selection.baseOffset, 12);

        final res0092 = formatter.formatEditUpdate(
          _val(''),
          _val('00923121234567'),
        );
        expect(res0092.text, '0312-1234567');

        final res3 = formatter.formatEditUpdate(_val(''), _val('3451234567'));
        expect(res3.text, '0345-1234567');
      },
    );

    test(
      'formats international mode and normalizes pasted 03, 0092, 3 numbers',
      () {
        const formatter = PhoneInputFormatter(
          mode: PhoneInputFormatMode.international,
        );
        final res = formatter.formatEditUpdate(_val(''), _val('03001234567'));
        expect(res.text, '+92 300 1234567');
        expect(res.selection.baseOffset, 15);

        final res0092 = formatter.formatEditUpdate(
          _val(''),
          _val('00923121234567'),
        );
        expect(res0092.text, '+92 312 1234567');

        final res3 = formatter.formatEditUpdate(_val(''), _val('3451234567'));
        expect(res3.text, '+92 345 1234567');

        final partial = formatter.formatEditUpdate(_val(''), _val('92300'));
        expect(partial.text, '+92 300');
      },
    );
  });

  group('IbanInputFormatter', () {
    const formatter = IbanInputFormatter();

    test('uppercases, groups in 4s, and limits to 24 characters', () {
      final res = formatter.formatEditUpdate(
        _val(''),
        _val('pk36scbl0000001123456702extra'),
      );
      expect(res.text, 'PK36 SCBL 0000 0011 2345 6702');
      expect(res.selection.baseOffset, 29);
    });
  });

  group('PkrCurrencyInputFormatter', () {
    const formatter = PkrCurrencyInputFormatter();

    test('formats South Asian commas and decimals while preserving cursor', () {
      final res = formatter.formatEditUpdate(_val(''), _val('1234567.89'));
      expect(res.text, '12,34,567.89');
      expect(res.selection.baseOffset, 12);

      // Leading dot converts to 0.
      final dotRes = formatter.formatEditUpdate(_val(''), _val('.5'));
      expect(dotRes.text, '0.5');

      // Empty stays empty
      final emptyRes = formatter.formatEditUpdate(_val('1'), _val(''));
      expect(emptyRes.text, '');
    });

    test(
      'respects symbol prefix, maxIntegerDigits, and allowDecimals: false',
      () {
        const symFormatter = PkrCurrencyInputFormatter(
          symbol: 'Rs. ',
          allowDecimals: false,
        );
        final res = symFormatter.formatEditUpdate(_val(''), _val('150000.99'));
        expect(res.text, 'Rs. 1,50,00,099');

        final overflow = formatter.formatEditUpdate(
          _val('12,34,56,78,90,12'),
          _val('12,34,56,78,90,123'),
        );
        expect(overflow.text, '1,23,45,67,89,012');
        expect(overflow.selection.baseOffset, 17);
      },
    );
  });

  group('Widget integration tests', () {
    testWidgets(
      'EditableText with CnicInputFormatter formats user input live',
      (tester) async {
        final controller = TextEditingController();
        final focusNode = FocusNode();
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFFFFFFFF),
            builder: (context, child) => EditableText(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(color: Color(0xFF000000)),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF888888),
              inputFormatters: const [CnicInputFormatter()],
            ),
          ),
        );

        await tester.enterText(find.byType(EditableText), '3520212345671');
        expect(controller.text, '35202-1234567-1');
      },
    );

    testWidgets(
      'EditableText with PkrCurrencyInputFormatter formats PKR live',
      (tester) async {
        final controller = TextEditingController();
        final focusNode = FocusNode();
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFFFFFFFF),
            builder: (context, child) => EditableText(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(color: Color(0xFF000000)),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF888888),
              inputFormatters: const [PkrCurrencyInputFormatter()],
            ),
          ),
        );

        await tester.enterText(find.byType(EditableText), '1500000.50');
        expect(controller.text, '15,00,000.50');
      },
    );
  });
}
