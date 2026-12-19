import 'package:flutter_test/flutter_test.dart';
import 'package:pak_core_utils/pak_core_utils.dart';

void main() {
  group('PhoneValidator & TelecomDetector', () {
    test(
      'supports +92, 0092, 03, and 3 formats and normalizes consistently',
      () {
        const inputs = [
          '+923001234567',
          '+92 300-1234567',
          '00923001234567',
          '03001234567',
          '0300-1234567',
          '3001234567',
        ];

        PhoneInfo? first;
        for (final input in inputs) {
          final result = PhoneValidator.validate(input);
          expect(result.isValid, isTrue, reason: 'Failed for $input');
          final info = result.data!;
          expect(info.nationalDigits, '3001234567');
          expect(info.localFormat, '03001234567');
          expect(info.localDashedFormat, '0300-1234567');
          expect(info.e164Format, '+923001234567');
          expect(info.internationalFormat, '+92 300 1234567');
          expect(info.prefix, '0300');
          expect(info.operator, TelecomOperator.jazz);
          first ??= info;
          expect(info, equals(first));
          expect(info.hashCode, equals(first.hashCode));
        }
        expect(first.toString(), contains('+923001234567'));
      },
    );

    test('detects all Pakistani telecom operators and input formats', () {
      expect(TelecomDetector.detect('03001234567'), TelecomOperator.jazz);
      expect(TelecomDetector.detect('00923001234567'), TelecomOperator.jazz);
      expect(TelecomDetector.detect('923001234567'), TelecomOperator.jazz);
      expect(TelecomDetector.detect('3001234567'), TelecomOperator.jazz);
      expect(TelecomDetector.detect('03211234567'), TelecomOperator.jazz);
      expect(TelecomDetector.detect('03121234567'), TelecomOperator.zong);
      expect(TelecomDetector.detect('03451234567'), TelecomOperator.telenor);
      expect(TelecomDetector.detect('03331234567'), TelecomOperator.ufone);
      expect(TelecomDetector.detect('03551234567'), TelecomOperator.sco);
      expect(TelecomDetector.detect('03391234567'), TelecomOperator.onic);
      expect(TelecomDetector.detect('03991234567'), TelecomOperator.unknown);
      expect(TelecomDetector.detect('123'), TelecomOperator.unknown);
    });

    test('operator metadata properties are populated', () {
      for (final op in TelecomOperator.values) {
        expect(op.displayName, isNotEmpty);
        expect(op.shortCode, isNotEmpty);
        expect(op.brandColorHex, startsWith('#'));
      }
    });

    test('rejects invalid phone numbers and supports requireKnownOperator', () {
      expect(PhoneValidator.validate('').errorCode, 'PHONE_EMPTY');
      expect(
        PhoneValidator.validate('0300abc4567').errorCode,
        'PHONE_INVALID_CHARACTERS',
      );
      expect(
        PhoneValidator.validate('0300+1234567').errorCode,
        'PHONE_INVALID_FORMAT',
      );
      expect(
        PhoneValidator.validate('+447911123456').errorCode,
        'PHONE_INVALID_COUNTRY_CODE',
      );
      expect(
        PhoneValidator.validate('02135678901').errorCode,
        'PHONE_INVALID_LENGTH_OR_PREFIX',
      );
      expect(
        PhoneValidator.validate('0300123456').errorCode,
        'PHONE_INVALID_LENGTH_OR_PREFIX',
      );

      // Unknown prefix 0399
      expect(PhoneValidator.isValid('03991234567'), isTrue);
      expect(
        PhoneValidator.isValid('03991234567', requireKnownOperator: true),
        isFalse,
      );
      expect(
        PhoneValidator.validate(
          '03991234567',
          requireKnownOperator: true,
        ).errorCode,
        'PHONE_UNKNOWN_OPERATOR',
      );

      expect(PhoneValidator.toE164('03001234567'), '+923001234567');
      expect(PhoneValidator.toLocal('+923001234567'), '03001234567');
      expect(PhoneValidator.toE164('bad'), isNull);
    });
  });
}
