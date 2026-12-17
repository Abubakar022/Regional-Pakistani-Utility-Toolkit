/// Zero-dependency Pakistani & South Asian fintech, validation, formatting,
/// telecom detection, and PKR currency-to-words toolkit.
///
/// ## Features
/// - **Validators:** [CnicValidator], [PhoneValidator], [IbanValidator],
///   [NtnValidator], and [PostalCodeValidator], all returning structured
///   [ValidationResult] objects without throwing.
/// - **Cursor-Safe Formatters:** [CnicInputFormatter], [PhoneInputFormatter],
///   [IbanInputFormatter], and [PkrCurrencyInputFormatter].
/// - **Telecom Detection:** [TelecomDetector] and [TelecomOperator] metadata
///   for Jazz, Zong, Telenor, Ufone, SCO, and Onic.
/// - **PKR Currency & Words:** [PkrFormatter] (Lakhs/Crores/Arabs grouping) and
///   [PkrToWords] (English & Roman Urdu up to 999 Arab with Paisa support).
library;

// Currency
export 'src/currency/pkr_currency.dart';
export 'src/currency/pkr_to_words.dart';

// Formatters
export 'src/formatters/cnic_input_formatter.dart';
export 'src/formatters/iban_input_formatter.dart';
export 'src/formatters/phone_input_formatter.dart';
export 'src/formatters/pkr_currency_input_formatter.dart';

// Models
export 'src/models/cnic_info.dart';
export 'src/models/iban_info.dart';
export 'src/models/ntn_info.dart';
export 'src/models/postal_code_info.dart';
export 'src/models/validation_result.dart';

// Telecom
export 'src/telecom/phone_info.dart';
export 'src/telecom/telecom_operator.dart';

// Validators
export 'src/validators/cnic_validator.dart';
export 'src/validators/iban_validator.dart';
export 'src/validators/ntn_validator.dart';
export 'src/validators/phone_validator.dart';
export 'src/validators/postal_code_validator.dart';
