## 1.0.1

- Shortened `pubspec.yaml` `description` to comply with pub.dev's 60–180 character guideline.
- Verified `repository` and `issue_tracker` URLs in `pubspec.yaml`.
- Applied `dart format .` across all Dart files to resolve formatting checks.

## 1.0.0

- **Validators & Structured Results:** Added `CnicValidator`, `PhoneValidator`, `IbanValidator` (ISO 13616 MOD-97-10), `NtnValidator`, and `PostalCodeValidator`, all returning immutable `ValidationResult<T>` objects without throwing exceptions.
- **Cursor-Safe Formatters:** Added `CnicInputFormatter`, `PhoneInputFormatter` (local and international modes), `IbanInputFormatter`, and `PkrCurrencyInputFormatter` handling paste, mid-string edits, and backspace across separators.
- **Telecom Operator Detection:** Added `TelecomDetector` and `TelecomOperator` metadata for Jazz, Zong, Telenor, Ufone, SCO (SCOM), and Onic.
- **PKR Currency & Number-to-Words:** Added `PkrFormatter` (South Asian Lakhs/Crores/Arabs grouping and compact formatting) and `PkrToWords` supporting English and Roman Urdu up to `999,999,999,999.99` with Paisa, negative values, and zero without floating-point precision loss.
- **Example App & Tests:** Added interactive Flutter demo app in `example/` and comprehensive unit and widget test suite.
