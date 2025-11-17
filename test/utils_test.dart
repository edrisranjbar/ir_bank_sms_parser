import 'package:test/test.dart';
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

void main() {
  group('TextUtils', () {
    test('toEnglishDigits should convert Persian digits to English', () {
      expect(toEnglishDigits('۱۲۳۴'), equals('1234'));
      expect(toEnglishDigits('۰۱۲۳۴۵۶۷۸۹'), equals('0123456789'));
      expect(toEnglishDigits('مبلغ: ۱۰۰,۰۰۰'), equals('مبلغ: 100,000'));
    });

    test('normalizeWhitespace should normalize whitespace', () {
      expect(normalizeWhitespace('  hello   world  '), equals('hello world'));
      expect(normalizeWhitespace('test\t\n\r  text'), equals('test text'));
    });

    test('removeWhitespace should remove all whitespace', () {
      expect(removeWhitespace('hello world'), equals('helloworld'));
      expect(removeWhitespace('test\t\n\r  text'), equals('testtext'));
    });

    test('extractAmount should extract amount from text', () {
      expect(extractAmount('۱۰۰,۰۰۰ ریال'), equals(100000));
      expect(extractAmount('1,000,000 تومان'), equals(1000000));
      expect(extractAmount('5000'), equals(5000));
      expect(extractAmount('مبلغ: ۱۰۰.۰۰۰'), equals(100000));
      expect(extractAmount('no amount here'), isNull);
    });

    test('extractAllAmounts should extract all amounts', () {
      expect(
        extractAllAmounts('خرید ۱۰۰,۰۰۰ ریال موجودی: ۵,۰۰۰,۰۰۰'),
        equals([100000, 5000000]),
      );
      expect(
        extractAllAmounts('مبلغ ۵۰۰ موجودی ۱۰۰۰'),
        equals([500, 1000]),
      );
    });
  });

  group('DateUtils', () {
    test('extractDate should extract date from various formats', () {
      final date1 = extractDate('1403/01/15');
      expect(date1, isNotNull);

      final date2 = extractDate('1403-01-15 14:30');
      expect(date2, isNotNull);
      expect(date2!.hour, equals(14));
      expect(date2.minute, equals(30));

      final date3 = extractDate('15 فروردین 1403');
      expect(date3, isNotNull);

      final date4 = extractDate('2024-01-15 14:30:00');
      expect(date4, isNotNull);
      expect(date4!.year, equals(2024));
    });

    test('extractDate should return null for invalid dates', () {
      expect(extractDate('no date here'), isNull);
      expect(extractDate('invalid date format'), isNull);
    });

    test('formatPersianDate should format DateTime to Persian date', () {
      final date = DateTime(2024, 1, 15);
      final formatted = formatPersianDate(date);
      expect(formatted, matches(RegExp(r'\d{4}/\d{2}/\d{2}')));
    });
  });
}

