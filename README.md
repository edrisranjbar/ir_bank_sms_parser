# ir_bank_sms_parser

A Dart package for parsing Iranian bank SMS messages and extracting transaction information in a unified format.

## Features

- 🏦 **Multi-bank support**: Extensible architecture for adding new banks
- 🔄 **Unified format**: All transactions are parsed into a consistent `Transaction` model
- 🌐 **Persian/Farsi support**: Handles Persian digits, text, and date formats
- 🧪 **Well tested**: Comprehensive test coverage
- 📦 **Production ready**: Clean, typed, and easy to extend

## Supported Banks

- ✅ **BluBank (بلو بانک)** - Purchase, withdrawal, deposit, transfer, and payment transactions

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  ir_bank_sms_parser: ^0.1.0
```

Then run:

```bash
dart pub get
```

## Usage

### Basic Usage

```dart
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

// Create a parser for a specific bank
final parser = BluBankParser();

// Parse an SMS message
const sms = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کارت ****1234
موجودی: ۵,۰۰۰,۰۰۰ ریال
کد پیگیری: 123456789''';

final transaction = parser.parse(sms);

if (transaction != null) {
  print('Amount: ${transaction.amount}'); // 100000
  print('Type: ${transaction.type}'); // خرید
  print('Direction: ${transaction.direction}'); // TransactionDirection.out
  print('Card: ${transaction.cardMask}'); // ****1234
  print('Balance: ${transaction.balance}'); // 5000000
  print('Reference: ${transaction.reference}'); // 123456789
  print('Bank: ${transaction.bankName}'); // BluBank
}
```

### Using the Parser Registry

The `ParserRegistry` automatically detects which bank the SMS is from:

```dart
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

final registry = ParserRegistry();

// Automatically finds the right parser
final transaction = registry.parse(sms);

if (transaction != null) {
  print('Parsed transaction from ${transaction.bankName}');
}
```

### Utility Functions

The package provides utility functions for text processing:

```dart
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

// Convert Persian digits to English
final english = toEnglishDigits('۱۲۳۴'); // '1234'

// Normalize whitespace
final normalized = normalizeWhitespace('  hello   world  '); // 'hello world'

// Extract amount
final amount = extractAmount('۱۰۰,۰۰۰ ریال'); // 100000

// Extract date
final date = extractDate('1403/01/15 14:30'); // DateTime object
```

## Transaction Model

The `Transaction` class provides a unified structure for all parsed transactions:

```dart
class Transaction {
  final int amount;                    // Amount in Rials
  final String type;                   // Transaction type (e.g., "خرید", "واریز")
  final String? cardMask;              // Masked card number (e.g., "****1234")
  final int? balance;                  // Account balance after transaction
  final String? reference;             // Transaction reference/tracking code
  final DateTime? date;                // Transaction date and time
  final TransactionDirection direction; // 'in' or 'out'
  final String bankName;               // Name of the bank
  final Map<String, dynamic>? metadata; // Additional raw data
}
```

## Adding Support for New Banks

To add support for a new bank, create a parser class that implements `BankParser`:

```dart
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

class MyBankParser implements BankParser {
  @override
  String get bankName => 'MyBank';

  @override
  bool canParse(String sms) {
    // Check if SMS is from this bank
    return sms.contains('MyBank');
  }

  @override
  Transaction? parse(String sms) {
    // Parse the SMS and return a Transaction
    // Use utility functions: extractAmount, extractDate, etc.
    return Transaction(
      amount: extractAmount(sms)!,
      type: 'خرید',
      direction: TransactionDirection.out,
      bankName: bankName,
    );
  }
}
```

Then register it in `ParserRegistry`:

```dart
final registry = ParserRegistry.custom([
  BluBankParser(),
  MyBankParser(),
]);
```

## Testing

Run the tests with:

```bash
dart test
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Authors

- **Edris Ranjbar** - Co-founder of [itadbeer](https://itadbeer.com)

This package is used in the "Bede Bessoon" app by itadbeer.

## Acknowledgments

- Special thanks to the Iranian banking community for their feedback and support

