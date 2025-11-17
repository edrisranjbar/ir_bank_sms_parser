import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

void main() {
  // Example 1: Using a specific parser
  print('=== Example 1: Using BluBankParser ===');
  final parser = BluBankParser();

  const sms1 = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کارت ****1234
موجودی: ۵,۰۰۰,۰۰۰ ریال
کد پیگیری: 123456789''';

  final transaction1 = parser.parse(sms1);
  if (transaction1 != null) {
    print('Amount: ${transaction1.amount}');
    print('Type: ${transaction1.type}');
    print('Direction: ${transaction1.direction}');
    print('Card: ${transaction1.cardMask}');
    print('Balance: ${transaction1.balance}');
    print('Reference: ${transaction1.reference}');
    print('Bank: ${transaction1.bankName}');
  }

  print('\n=== Example 2: Using ParserRegistry ===');
  final registry = ParserRegistry();

  const sms2 = '''بلو بانک
واریز ۲,۰۰۰,۰۰۰ ریال
موجودی: ۷,۰۰۰,۰۰۰ ریال''';

  final transaction2 = registry.parse(sms2);
  if (transaction2 != null) {
    print('Parsed transaction from ${transaction2.bankName}');
    print('Amount: ${transaction2.amount}');
    print('Type: ${transaction2.type}');
    print('Direction: ${transaction2.direction}');
  }

  print('\n=== Example 3: Using utility functions ===');
  final persianText = 'مبلغ: ۱۰۰,۰۰۰ ریال';
  final englishText = toEnglishDigits(persianText);
  print('Persian: $persianText');
  print('English: $englishText');

  final amount = extractAmount(persianText);
  print('Extracted amount: $amount');

  final date = extractDate('1403/01/15 14:30');
  print('Extracted date: $date');
}

