/// Pakistani mobile network operators identified by PTA-allocated prefixes.
///
/// > **Note on MNP:** Detection is based on the original prefix allocated by the
/// > Pakistan Telecommunication Authority (PTA). Subscribers who ported their
/// > number via Mobile Number Portability (MNP) retain their original prefix.
enum TelecomOperator {
  /// Jazz (including legacy Warid prefixes `0320`–`0329` and `0300`–`0309`).
  jazz(
    displayName: 'Jazz',
    shortCode: 'JAZZ',
    brandColorHex: '#D71920',
    prefixes: [
      '0300',
      '0301',
      '0302',
      '0303',
      '0304',
      '0305',
      '0306',
      '0307',
      '0308',
      '0309',
      '0320',
      '0321',
      '0322',
      '0323',
      '0324',
      '0325',
      '0326',
      '0327',
      '0328',
      '0329',
    ],
  ),

  /// Zong 4G (CMPak) — prefixes `0310`–`0319`.
  zong(
    displayName: 'Zong',
    shortCode: 'ZONG',
    brandColorHex: '#8CC63F',
    prefixes: [
      '0310',
      '0311',
      '0312',
      '0313',
      '0314',
      '0315',
      '0316',
      '0317',
      '0318',
      '0319',
    ],
  ),

  /// Telenor Pakistan — prefixes `0340`–`0349`.
  telenor(
    displayName: 'Telenor',
    shortCode: 'TELENOR',
    brandColorHex: '#0077C8',
    prefixes: [
      '0340',
      '0341',
      '0342',
      '0343',
      '0344',
      '0345',
      '0346',
      '0347',
      '0348',
      '0349',
    ],
  ),

  /// Ufone (PTML) — prefixes `0330`–`0338`.
  ufone(
    displayName: 'Ufone',
    shortCode: 'UFONE',
    brandColorHex: '#FF6B00',
    prefixes: [
      '0330',
      '0331',
      '0332',
      '0333',
      '0334',
      '0335',
      '0336',
      '0337',
      '0338',
    ],
  ),

  /// Special Communications Organization (SCOM) — prefix `0355` (AJK & GB).
  sco(
    displayName: 'SCO (SCOM)',
    shortCode: 'SCO',
    brandColorHex: '#006838',
    prefixes: ['0355'],
  ),

  /// Onic Pakistan — prefix `0339`.
  onic(
    displayName: 'Onic',
    shortCode: 'ONIC',
    brandColorHex: '#6C2BD9',
    prefixes: ['0339'],
  ),

  /// Unrecognized or unallocated mobile prefix.
  unknown(
    displayName: 'Unknown',
    shortCode: 'UNKNOWN',
    brandColorHex: '#6B7280',
    prefixes: [],
  );

  /// Human-readable operator name.
  final String displayName;

  /// Short uppercase identifier for badges or analytics.
  final String shortCode;

  /// Brand hex color string (e.g. `'#D71920'`).
  final String brandColorHex;

  /// List of 4-digit local prefixes (`03XX`) assigned to this operator.
  final List<String> prefixes;

  const TelecomOperator({
    required this.displayName,
    required this.shortCode,
    required this.brandColorHex,
    required this.prefixes,
  });
}

/// Detects the Pakistani [TelecomOperator] from a mobile phone number or prefix.
///
/// Accepts local (`03001234567`, `3001234567`), international (`+923001234567`,
/// `00923001234567`), or partial prefix inputs (`0300`, `0312-`, etc.).
///
/// ```dart
/// TelecomDetector.detect('+923001234567'); // TelecomOperator.jazz
/// TelecomDetector.detect('03121234567');   // TelecomOperator.zong
/// TelecomDetector.detect('03391234567');   // TelecomOperator.onic
/// ```
abstract final class TelecomDetector {
  static final Map<String, TelecomOperator> _prefixMap = {
    for (final op in TelecomOperator.values)
      for (final prefix in op.prefixes) prefix: op,
  };

  /// Detects the [TelecomOperator] for [input], or returns
  /// [TelecomOperator.unknown] if the prefix does not match any known operator.
  static TelecomOperator detect(String input) {
    final prefix = extractLocalPrefix(input);
    if (prefix == null) return TelecomOperator.unknown;
    return _prefixMap[prefix] ?? TelecomOperator.unknown;
  }

  /// Extracts a normalized 4-digit local prefix (`03XX`) from [input],
  /// or returns `null` if [input] does not contain enough digits.
  static String? extractLocalPrefix(String input) {
    var digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;

    if (digits.startsWith('0092')) {
      digits = digits.substring(4);
    } else if (digits.startsWith('92') && digits.length >= 5) {
      digits = digits.substring(2);
    }

    if (digits.startsWith('3')) {
      digits = '0$digits';
    }

    if (digits.length < 4 || !digits.startsWith('03')) {
      return null;
    }

    return digits.substring(0, 4);
  }
}
