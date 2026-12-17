# pak_core_utils

Zero-dependency, pure Dart & Flutter utility, validation, formatting, telecom detection, and PKR currency-to-words toolkit built for Pakistani and South Asian fintech, e-commerce, and enterprise applications.

Works across all 6 Flutter platforms (**Android, iOS, Web, Windows, macOS, Linux**) with **zero third-party dependencies**.

## Features

| Module | Capabilities |
| :--- | :--- |
| **CNIC Validator & Masking** | Validates 13-digit CNIC (`XXXXX-XXXXXXX-X`), extracts `CnicGender` & `CnicProvince`, masks (`35202-*******-1`) |
| **Phone & Telecom Detector** | Normalizes `+92`, `0092`, `03`, `3` formats to E.164/local; detects **Jazz, Zong, Telenor, Ufone, SCO, Onic** |
| **IBAN Validator** | Official ISO 13616 MOD-97-10 checksum verification for 24-char `PK` IBANs + Pakistani bank name lookup |
| **NTN & Postal Codes** | FBR NTN (`XXXXXXX-X`) validation and 5-digit Pakistan Post region & major city lookup |
| **Cursor-Safe Formatters** | `CnicInputFormatter`, `PhoneInputFormatter`, `IbanInputFormatter`, `PkrCurrencyInputFormatter` |
| **PKR Currency & Words** | Lakhs/Crores grouping (`Rs. 1,50,000`) + exact Number-to-Words in **English & Roman Urdu** up to 99+ Arab |

## Installation

```yaml
dependencies:
  pak_core_utils: ^1.0.0
```

## Quick Start

### 1. CNIC Validation & Metadata

```dart
import 'package:pak_core_utils/pak_core_utils.dart';

final result = CnicValidator.validate('35202-1234567-1');
if (result.isValid) {
  final cnic = result.data!;
  print(cnic.province.displayName); // Punjab
  print(cnic.gender.displayName);   // Male
  print(cnic.masked);               // 35202-*******-1
}
```

### 2. Pakistani Mobile Number & Telecom Detection

```dart
final phone = PhoneValidator.validate('+92 300 1234567');
if (phone.isValid) {
  print(phone.data!.e164Format);           // +923001234567
  print(phone.data!.localFormat);          // 03001234567
  print(phone.data!.operator.displayName); // Jazz
}
```

### 3. IBAN Validation (ISO 13616 MOD-97-10)

```dart
final iban = IbanValidator.validate('PK36 SCBL 0000 0011 2345 6702');
if (iban.isValid) {
  print(iban.data!.bankCode); // SCBL
  print(iban.data!.bankName); // Standard Chartered Bank (Pakistan)
}
```

### 4. PKR Formatting & Number-to-Words (English & Roman Urdu)

```dart
print(PkrFormatter.format(150000));        // Rs. 1,50,000
print(PkrFormatter.formatCompact(15000000)); // Rs. 1.50 Crore

print(PkrToWords.convert('1250.50'));
// One Thousand Two Hundred Fifty Rupees and Fifty Paisa Only

print(PkrToWords.convert('1250.50', language: PkrWordLanguage.romanUrdu));
// Ek Hazaar Do Sau Pachaas Rupay aur Pachaas Paisay Sirf
```

### 5. Cursor-Safe Flutter `TextInputFormatter`s

```dart
TextField(
  keyboardType: TextInputType.number,
  inputFormatters: const [CnicInputFormatter()],
)
```

## License

MIT License — see [LICENSE](LICENSE) for details.
