import 'package:test/test.dart';
import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

void main() {
  group('Real BluBank SMS Messages', () {
    late BluBankParser parser;

    setUp(() {
      parser = BluBankParser();
    });

    test('should parse transfer out (انتقال پل)', () {
      const sms = '''بلو



انتقال پل

 ادریس عزیز، 54,210,000 ریال از حساب شما پرید.

 موجودی: 3,117 ریال

۲۲:۱۰

۱۴۰۴.۰۸.۲۰''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(54210000));
      expect(transaction.direction, equals(TransactionDirection.out));
      expect(transaction.bankName, equals('BluBank'));
      expect(transaction.date, isNotNull);
      // Date should be 1404.08.20 22:10 (Persian calendar)
      expect(transaction.date!.year, equals(2025)); // 1404 + 621
      expect(transaction.date!.month, equals(8));
      expect(transaction.date!.day, equals(20));
      expect(transaction.date!.hour, equals(22));
      expect(transaction.date!.minute, equals(10));
    });

    test('should parse box transfer in (آن باکس)', () {
      const sms = '''بلو

آن باکس

ادریس عزیز، مبلغ 50,000,000 ریال از باکس خانه به حساب شما نشست.

موجودی حساب: 54,223,957 ریال

موجودی باکس خانه شما: 0 ریال

۲۲:۰۹

۱۴۰۴.۰۸.۲۰''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(50000000));
      expect(transaction.direction, equals(TransactionDirection.in_));
      expect(transaction.bankName, equals('BluBank'));
      expect(transaction.date, isNotNull);
      expect(transaction.date!.hour, equals(22));
      expect(transaction.date!.minute, equals(9));
    });

    test('should parse withdrawal (برداشت پول)', () {
      const sms = '''بلو

برداشت پول

ادریس عزیز، 3,557,220 ریال از حساب شما پرید.

موجودی: 4,223,957 ریال

۲۲:۰۸

۱۴۰۴.۰۸.۲۰''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(3557220));
      expect(transaction.direction, equals(TransactionDirection.out));
      expect(transaction.bankName, equals('BluBank'));
      expect(transaction.date, isNotNull);
      expect(transaction.date!.hour, equals(22));
      expect(transaction.date!.minute, equals(8));
    });

    test('should parse another withdrawal', () {
      const sms = '''بلو

برداشت پول

ادریس عزیز، 3,370,000 ریال از حساب شما پرید.

موجودی: 7,781,177 ریال

۲۱:۵۱

۱۴۰۴.۰۸.۲۰''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(3370000));
      expect(transaction.direction, equals(TransactionDirection.out));
      expect(transaction.bankName, equals('BluBank'));
      expect(transaction.date, isNotNull);
      expect(transaction.date!.hour, equals(21));
      expect(transaction.date!.minute, equals(51));
    });

    test('should parse transfer out (انتقال پل) - second one', () {
      const sms = '''بلو

انتقال پل

 ادریس عزیز، 6,250,000 ریال از حساب شما پرید.

 موجودی: 2,656,177 ریال

۱۵:۲۹

۱۴۰۴.۰۸.۲۰''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(6250000));
      expect(transaction.direction, equals(TransactionDirection.out));
      expect(transaction.bankName, equals('BluBank'));
      expect(transaction.date, isNotNull);
      expect(transaction.date!.hour, equals(15));
      expect(transaction.date!.minute, equals(29));
    });

    test('should parse deposit (واریز پول)', () {
      const sms = '''بلو

واریز پول

ادریس عزیز، 125,000,000 ریال به حساب شما نشست.

موجودی: 127,661,177 ریال

۴:۴۳

۱۴۰۴.۰۸.۲۰''';

      final transaction = parser.parse(sms);

      expect(transaction, isNotNull);
      expect(transaction!.amount, equals(125000000));
      expect(transaction.direction, equals(TransactionDirection.in_));
      expect(transaction.bankName, equals('BluBank'));
      expect(transaction.date, isNotNull);
      expect(transaction.date!.hour, equals(4));
      expect(transaction.date!.minute, equals(43));
    });
  });
}

