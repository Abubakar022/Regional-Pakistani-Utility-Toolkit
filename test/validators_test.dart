import 'package:flutter_test/flutter_test.dart';
import 'package:pak_core_utils/pak_core_utils.dart';

void main() {
  group('ValidationResult', () {
    test('equality, hashCode, and toString work for valid and invalid', () {
      final a = ValidationResult.valid(String.fromCharCode(65));
      const b = ValidationResult.valid('A');
      const c = ValidationResult<String>.invalid('bad', errorCode: 'ERR');
      final d = ValidationResult<String>.invalid(
        '${String.fromCharCode(98)}ad',
        errorCode: 'ERR',
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.toString(), contains('valid'));
      expect(c, equals(d));
      expect(c.hashCode, equals(d.hashCode));
      expect(c.toString(), contains('ERR: bad'));
      expect(a == c, isFalse);
    });
  });

  group('CnicValidator', () {
    test('validates formatted and unformatted CNICs with metadata', () {
      final maleResult = CnicValidator.validate('35202-1234567-1');
      expect(maleResult.isValid, isTrue);
      final male = maleResult.data!;
      expect(male.digits, '3520212345671');
      expect(male.formatted, '35202-1234567-1');
      expect(male.masked, '35202-*******-1');
      expect(male.gender, CnicGender.male);
      expect(male.genderDigit, 1);
      expect(male.province, CnicProvince.punjab);
      expect(male.provinceCode, '3');
      expect(male.divisionDistrictTehsilCode, '35202');
      expect(male.familyNumber, '1234567');
      expect(male.toString(), contains('Punjab'));

      final femaleResult = CnicValidator.validate('4210198765432');
      expect(femaleResult.isValid, isTrue);
      final female = femaleResult.data!;
      expect(female.gender, CnicGender.female);
      expect(female.province, CnicProvince.sindh);
      expect(female.formatted, '42101-9876543-2');
      expect(female.masked, '42101-*******-2');
    });

    test('maps all province codes 1..8 and 9 as unknown', () {
      final expected = {
        '1': CnicProvince.kpk,
        '2': CnicProvince.fata,
        '3': CnicProvince.punjab,
        '4': CnicProvince.sindh,
        '5': CnicProvince.balochistan,
        '6': CnicProvince.islamabad,
        '7': CnicProvince.gilgitBaltistan,
        '8': CnicProvince.azadKashmir,
        '9': CnicProvince.unknown,
      };
      for (final entry in expected.entries) {
        final res = CnicValidator.validate('${entry.key}2345-1234567-1');
        expect(res.isValid, isTrue);
        expect(res.data!.province, entry.value);
      }
    });

    test('rejects invalid, empty, all-zero, and 0-prefixed CNICs', () {
      expect(CnicValidator.validate('').errorCode, 'CNIC_EMPTY');
      expect(CnicValidator.validate('   ').errorCode, 'CNIC_EMPTY');
      expect(
        CnicValidator.validate('35202-123456-1').errorCode,
        'CNIC_INVALID_FORMAT',
      );
      expect(
        CnicValidator.validate('35202-1234567-a').errorCode,
        'CNIC_INVALID_FORMAT',
      );
      expect(
        CnicValidator.validate('00000-0000000-0').errorCode,
        'CNIC_ALL_ZEROS',
      );
      expect(
        CnicValidator.validate('05202-1234567-1').errorCode,
        'CNIC_INVALID_PROVINCE',
      );
      expect(CnicValidator.isValid('invalid'), isFalse);
      expect(CnicValidator.format('invalid'), isNull);
      expect(CnicValidator.mask('invalid'), isNull);
      expect(CnicValidator.format('3520212345671'), '35202-1234567-1');
      expect(CnicValidator.mask('3520212345671'), '35202-*******-1');
    });

    test('CnicInfo equality and hashCode', () {
      final a = CnicValidator.validate('35202-1234567-1').data!;
      final b = CnicValidator.validate('3520212345671').data!;
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });

  group('IbanValidator', () {
    test('validates official Pakistani IBANs with MOD-97-10', () {
      final res = IbanValidator.validate('PK36 SCBL 0000 0011 2345 6702');
      expect(res.isValid, isTrue);
      final info = res.data!;
      expect(info.normalized, 'PK36SCBL0000001123456702');
      expect(info.formatted, 'PK36 SCBL 0000 0011 2345 6702');
      expect(info.countryCode, 'PK');
      expect(info.checkDigits, '36');
      expect(info.bankCode, 'SCBL');
      expect(info.bankName, 'Standard Chartered Bank (Pakistan)');
      expect(info.accountNumber, '0000001123456702');
      expect(info.toString(), contains('SCBL'));

      // Lowercase and unspaced
      final res2 = IbanValidator.validate('pk36scbl0000001123456702');
      expect(res2.isValid, isTrue);
      expect(res2.data, equals(info));
      expect(res2.data.hashCode, equals(info.hashCode));
    });

    test('rejects invalid country, length, format, and checksum', () {
      expect(IbanValidator.validate('').errorCode, 'IBAN_EMPTY');
      expect(
        IbanValidator.validate('GB29NWBK60161331926819').errorCode,
        'IBAN_INVALID_COUNTRY',
      );
      expect(
        IbanValidator.validate('PK36SCBL000000112345').errorCode,
        'IBAN_INVALID_LENGTH',
      );
      expect(
        IbanValidator.validate('PK3612340000001123456702').errorCode,
        'IBAN_INVALID_FORMAT',
      );
      // Tampered check digits
      expect(
        IbanValidator.validate('PK99SCBL0000001123456702').errorCode,
        'IBAN_INVALID_CHECKSUM',
      );
      expect(IbanValidator.isValid('PK99SCBL0000001123456702'), isFalse);
      expect(IbanValidator.format('PK99SCBL0000001123456702'), isNull);
      expect(IbanValidator.extractBankCode('PK36SCBL0000001123456702'), 'SCBL');
      expect(IbanValidator.bankNameForCode('mezn'), 'Meezan Bank Limited');
    });
  });

  group('NtnValidator', () {
    test('validates hyphenated and unhyphenated NTNs', () {
      final res = NtnValidator.validate('1234567-8');
      expect(res.isValid, isTrue);
      expect(res.data!.normalized, '1234567-8');
      expect(res.data!.digits, '12345678');
      expect(res.data!.registrationNumber, '1234567');
      expect(res.data!.checkDigit, '8');

      final res2 = NtnValidator.validate('12345678');
      expect(res2.isValid, isTrue);
      expect(res2.data, equals(res.data));
      expect(res2.data.hashCode, equals(res.data.hashCode));
      expect(res2.data.toString(), contains('1234567-8'));
    });

    test('rejects empty, malformed, and all-zero NTNs', () {
      expect(NtnValidator.validate('').errorCode, 'NTN_EMPTY');
      expect(NtnValidator.validate('123456-7').errorCode, 'NTN_INVALID_FORMAT');
      expect(NtnValidator.validate('0000000-0').errorCode, 'NTN_ALL_ZEROS');
      expect(NtnValidator.isValid('00000000'), isFalse);
      expect(NtnValidator.format('12345678'), '1234567-8');
      expect(NtnValidator.format('bad'), isNull);
    });
  });

  group('PostalCodeValidator', () {
    test('validates postal codes across all regions', () {
      final lahore = PostalCodeValidator.validate('54000');
      expect(lahore.isValid, isTrue);
      expect(lahore.data!.region, PostalRegion.punjab);
      expect(lahore.data!.majorCity, 'Lahore');
      expect(lahore.data.toString(), contains('Lahore'));

      const lahoreConst = PostalCodeInfo(
        code: '54000',
        region: PostalRegion.punjab,
        majorCity: 'Lahore',
      );
      expect(lahore.data, equals(lahoreConst));
      expect(lahore.data.hashCode, equals(lahoreConst.hashCode));

      expect(
        PostalCodeValidator.validate('44000').data!.region,
        PostalRegion.islamabad,
      );
      expect(
        PostalCodeValidator.validate('74200').data!.region,
        PostalRegion.sindh,
      );
      expect(
        PostalCodeValidator.validate('25000').data!.region,
        PostalRegion.kpk,
      );
      expect(
        PostalCodeValidator.validate('87300').data!.region,
        PostalRegion.balochistan,
      );
      expect(
        PostalCodeValidator.validate('13100').data!.region,
        PostalRegion.azadKashmir,
      );
      expect(
        PostalCodeValidator.validate('15100').data!.region,
        PostalRegion.gilgitBaltistan,
      );
    });

    test('rejects empty, malformed, and out-of-range postal codes', () {
      expect(PostalCodeValidator.validate('').errorCode, 'POSTAL_EMPTY');
      expect(
        PostalCodeValidator.validate('5400').errorCode,
        'POSTAL_INVALID_FORMAT',
      );
      expect(
        PostalCodeValidator.validate('05400').errorCode,
        'POSTAL_OUT_OF_RANGE',
      );
      expect(
        PostalCodeValidator.validate('99999').errorCode,
        'POSTAL_OUT_OF_RANGE',
      );
      expect(PostalCodeValidator.isValid('54000'), isTrue);
      expect(PostalCodeValidator.isValid('99999'), isFalse);
    });
  });
}
