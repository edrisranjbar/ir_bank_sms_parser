import 'package:test/test.dart';
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

void main() {
  group('ParserRegistry', () {
    test('should find parser for BluBank SMS', () {
      final registry = ParserRegistry();
      const sms = 'بلو بانک\nخرید ۱۰۰,۰۰۰ ریال';

      final parser = registry.findParser(sms);

      expect(parser, isNotNull);
      expect(parser, isA<BluBankParser>());
    });

    test('should return null for unsupported bank SMS', () {
      final registry = ParserRegistry();
      const sms = 'Some unknown bank\nخرید ۱۰۰,۰۰۰ ریال';

      final parser = registry.findParser(sms);

      expect(parser, isNull);
    });

    test('should parse SMS using registry', () {
      final registry = ParserRegistry();
      const sms = '''بلو بانک
خرید ۱۰۰,۰۰۰ ریال
کارت ****1234
موجودی: ۵,۰۰۰,۰۰۰ ریال''';

      final transaction = registry.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.bankName, equals('BluBank'));
      expect(transaction.amount, equals(100000));
    });

    test('should return null for unsupported bank', () {
      final registry = ParserRegistry();
      const sms = 'Unknown bank\nخرید ۱۰۰,۰۰۰ ریال';

      final transaction = registry.parse(sms);

      expect(transaction, isNull);
    });

    test('should return all registered parsers', () {
      final registry = ParserRegistry();

      expect(registry.parsers.length, greaterThan(0));
      expect(registry.parsers.first, isA<BluBankParser>());
    });
  });
}

