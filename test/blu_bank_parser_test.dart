import 'package:test/test.dart';
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

void main() {
  group('BluBankParser', () {
    late BluBankParser parser;

    setUp(() {
      parser = BluBankParser();
    });

    test('should identify BluBank SMS messages', () {
      expect(parser.canParse('بلو بانک\nخرید ۱۰۰,۰۰۰ ریال'), isTrue);
      expect(parser.canParse('BluBank\nPurchase 100,000 Rials'), isTrue);
      expect(parser.canParse('بلوبانک\nخرید'), isTrue);
      expect(parser.canParse('Some other bank SMS'), isFalse);
    });

    test('should parse purchase transaction with Persian digits', () {
      const sms = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کارت ****1234
موجودی: ۵,۰۰۰,۰۰۰ ریال
کد پیگیری: 123456789''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(100000));
      expect(transaction.type, equals('خرید'));
      expect(transaction.direction, equals(TransactionDirection.out));
      expect(transaction.cardMask, equals('****1234'));
      expect(transaction.balance, isNull); // Balance extraction disabled
      expect(transaction.reference, equals('123456789'));
      expect(transaction.bankName, equals('BluBank'));
    });

    test('should parse purchase transaction with English digits', () {
      const sms = '''بلو بانک
خرید 100,000 ریال
کارت ****1234
موجودی: 5,000,000 ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(100000));
      expect(transaction.type, equals('خرید'));
      expect(transaction.direction, equals(TransactionDirection.out));
      expect(transaction.cardMask, equals('****1234'));
      expect(transaction.balance, isNull); // Balance extraction disabled
    });

    test('should parse withdrawal transaction', () {
      const sms = '''بلو بانک
برداشت ۵۰۰,۰۰۰ ریال
کارت 1234****5678
موجودی: ۴,۵۰۰,۰۰۰ ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(500000));
      expect(transaction.type, equals('برداشت'));
      expect(transaction.direction, equals(TransactionDirection.out));
      expect(transaction.cardMask, isNotNull);
      expect(transaction.balance, isNull); // Balance extraction disabled
    });

    test('should parse deposit transaction', () {
      const sms = '''بلو بانک
واریز ۲,۰۰۰,۰۰۰ ریال
موجودی: ۷,۰۰۰,۰۰۰ ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(2000000));
      expect(transaction.type, equals('واریز'));
      expect(transaction.direction, equals(TransactionDirection.in_));
      expect(transaction.balance, isNull); // Balance extraction disabled
    });

    test('should parse payment transaction', () {
      const sms = '''بلو بانک
پرداخت ۷۵,۰۰۰ ریال
کارت ****5678
موجودی: ۱,۰۰۰,۰۰۰ ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(75000));
      expect(transaction.type, equals('پرداخت'));
      expect(transaction.direction, equals(TransactionDirection.out));
    });

    test('should parse transfer transaction', () {
      const sms = '''بلو بانک
انتقال ۱,۵۰۰,۰۰۰ ریال
موجودی: ۳,۵۰۰,۰۰۰ ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(1500000));
      expect(transaction.type, equals('انتقال'));
    });

    test('should extract date from SMS', () {
      const sms = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
تاریخ: 1403/01/15 14:30''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.date, isNotNull);
    });

    test('should handle SMS with extra whitespace', () {
      const sms = '''بلو بانک
   خرید   ۱۰۰,۰۰۰   ریال   
  کارت   ****1234   
  موجودی:   ۵,۰۰۰,۰۰۰   ریال   ''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(100000));
      expect(transaction.cardMask, equals('****1234'));
    });

    test('should handle SMS without card mask', () {
      const sms = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
موجودی: ۵,۰۰۰,۰۰۰ ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(100000));
      expect(transaction.cardMask, isNull);
    });

    test('should handle SMS without balance', () {
      const sms = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کارت ****1234''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(100000));
      expect(transaction.balance, isNull);
    });

    test('should handle SMS without reference', () {
      const sms = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کارت ****1234
موجودی: ۵,۰۰۰,۰۰۰ ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(100000));
      expect(transaction.reference, isNull);
    });

    test('should throw FormatException for invalid SMS', () {
      const sms = '''بلو بانک
Invalid format without amount''';

      expect(() => parser.parse(sms), throwsFormatException);
    });

    test('should return null for non-BluBank SMS', () {
      const sms = '''Some other bank
خرید ۱۰۰,۰۰۰ ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNull);
    });

    test('should handle mixed Persian and English text', () {
      const sms = '''بلو بانک / BluBank
خرید / Purchase: 100,000 ریال
کارت / Card: ****1234
موجودی / Balance: 5,000,000 ریال''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(100000));
      expect(transaction.cardMask, equals('****1234'));
      expect(transaction.balance, isNull); // Balance extraction disabled
    });

    test('should handle amounts with different separators', () {
      const sms1 = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال''';

      const sms2 = '''بلو بانک
خرید ۱۰۰.۰۰۰ ریال''';

      final transaction1 = parser.parse(sms1);
      final transaction2 = parser.parse(sms2);

      expect(transaction1!.amount, equals(100000));
      expect(transaction2!.amount, equals(100000));
    });

    test('should extract reference number in different formats', () {
      const sms1 = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کد پیگیری: 123456789''';

      const sms2 = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کد: 987654321''';

      final transaction1 = parser.parse(sms1);
      final transaction2 = parser.parse(sms2);

      expect(transaction1!.reference, equals('123456789'));
      expect(transaction2!.reference, equals('987654321'));
    });
  });
}
