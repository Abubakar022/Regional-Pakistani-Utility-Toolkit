// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pak_core_utils/pak_core_utils.dart';

void main() {
  runApp(const PakCoreUtilsDemoApp());
}

/// Interactive demo showcasing `pak_core_utils` validators, cursor-safe
/// formatters, real-time telecom operator badges, and PKR-to-words.
class PakCoreUtilsDemoApp extends StatelessWidget {
  /// Creates a [PakCoreUtilsDemoApp].
  const PakCoreUtilsDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'pak_core_utils Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF01411C),
        useMaterial3: true,
      ),
      home: const DemoHomePage(),
    );
  }
}

/// Interactive home page showcasing all `pak_core_utils` features.
class DemoHomePage extends StatefulWidget {
  /// Creates a [DemoHomePage].
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  final _cnicController = TextEditingController(text: '35202-1234567-1');
  final _phoneController = TextEditingController(text: '0300-1234567');
  final _ibanController = TextEditingController(
    text: 'PK36 SCBL 0000 0011 2345 6702',
  );
  final _amountController = TextEditingController(text: '1,50,000.50');

  PkrWordLanguage _language = PkrWordLanguage.english;

  @override
  void dispose() {
    _cnicController.dispose();
    _phoneController.dispose();
    _ibanController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Color _parseHexColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final cnicResult = CnicValidator.validate(_cnicController.text);
    final phoneResult = PhoneValidator.validate(_phoneController.text);
    final detectedOperator = TelecomDetector.detect(_phoneController.text);
    final ibanResult = IbanValidator.validate(_ibanController.text);
    final rawAmount = _amountController.text.replaceAll(',', '').trim();
    final wordsResult = rawAmount.isEmpty
        ? null
        : PkrToWords.tryConvert(rawAmount, language: _language);

    return Scaffold(
      appBar: AppBar(title: const Text('pak_core_utils Demo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: '1. CNIC Validator & Formatter',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _cnicController,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [CnicInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'CNIC (XXXXX-XXXXXXX-X)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                if (cnicResult.isValid)
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Chip(label: Text(cnicResult.data!.province.displayName)),
                      Chip(label: Text(cnicResult.data!.gender.displayName)),
                      Chip(label: Text('Masked: ${cnicResult.data!.masked}')),
                    ],
                  )
                else
                  Text(
                    cnicResult.errorMessage ?? 'Invalid CNIC',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: '2. Phone Validator & Telecom Badge',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: const [PhoneInputFormatter()],
                  decoration: InputDecoration(
                    labelText: 'Pakistani Mobile Number',
                    border: const OutlineInputBorder(),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Chip(
                        backgroundColor: _parseHexColor(
                          detectedOperator.brandColorHex,
                        ),
                        label: Text(
                          detectedOperator.displayName,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                if (phoneResult.isValid)
                  Text(
                    'E.164: ${phoneResult.data!.e164Format}  |  '
                    'Intl: ${phoneResult.data!.internationalFormat}',
                  )
                else
                  Text(
                    phoneResult.errorMessage ?? 'Invalid Phone',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: '3. IBAN Validator (ISO 13616 MOD-97-10)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _ibanController,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: const [IbanInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Pakistani IBAN (24 chars)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                if (ibanResult.isValid)
                  Text(
                    'Valid IBAN • Bank: ${ibanResult.data!.bankCode}'
                    '${ibanResult.data!.bankName != null ? ' (${ibanResult.data!.bankName})' : ''}',
                  )
                else
                  Text(
                    ibanResult.errorMessage ?? 'Invalid IBAN',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: '4. PKR Currency & Words Converter',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [PkrCurrencyInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Amount (PKR)',
                    prefixText: 'Rs. ',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                SegmentedButton<PkrWordLanguage>(
                  segments: const [
                    ButtonSegment(
                      value: PkrWordLanguage.english,
                      label: Text('English'),
                    ),
                    ButtonSegment(
                      value: PkrWordLanguage.romanUrdu,
                      label: Text('Roman Urdu'),
                    ),
                  ],
                  selected: {_language},
                  onSelectionChanged: (value) {
                    setState(() => _language = value.first);
                  },
                ),
                const SizedBox(height: 8),
                if (wordsResult != null && wordsResult.isValid) ...[
                  Text(
                    'Formatted: ${PkrFormatter.format(rawAmount)} '
                    '(${PkrFormatter.formatCompact(rawAmount)})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(wordsResult.data!),
                ] else if (wordsResult != null)
                  Text(
                    wordsResult.errorMessage ?? 'Invalid amount',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
