import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';

void main() {
  final parser = BluBankParser();

  // Real SMS messages from BluBank
  final smsMessages = [
    '''بلو



انتقال پل

 ادریس عزیز، 54,210,000 ریال از حساب شما پرید.

 موجودی: 3,117 ریال

۲۲:۱۰

۱۴۰۴.۰۸.۲۰''',
    '''بلو

آن باکس

ادریس عزیز، مبلغ 50,000,000 ریال از باکس خانه به حساب شما نشست.

موجودی حساب: 54,223,957 ریال

موجودی باکس خانه شما: 0 ریال

۲۲:۰۹

۱۴۰۴.۰۸.۲۰''',
    '''بلو

برداشت پول

ادریس عزیز، 3,557,220 ریال از حساب شما پرید.

موجودی: 4,223,957 ریال

۲۲:۰۸

۱۴۰۴.۰۸.۲۰''',
    '''بلو

برداشت پول

ادریس عزیز، 3,370,000 ریال از حساب شما پرید.

موجودی: 7,781,177 ریال

۲۱:۵۱

۱۴۰۴.۰۸.۲۰''',
    '''بلو

انتقال پل

 ادریس عزیز، 6,250,000 ریال از حساب شما پرید.

 موجودی: 2,656,177 ریال

۱۵:۲۹

۱۴۰۴.۰۸.۲۰''',
    '''بلو

واریز پول

ادریس عزیز، 125,000,000 ریال به حساب شما نشست.

موجودی: 127,661,177 ریال

۴:۴۳

۱۴۰۴.۰۸.۲۰''',
  ];

  print('=== Parsing Real BluBank SMS Messages ===\n');

  for (int i = 0; i < smsMessages.length; i++) {
    final sms = smsMessages[i];
    final transaction = parser.parse(sms);

    if (transaction != null) {
      print('Transaction ${i + 1}:');
      print('  Amount: ${transaction.amount.toString().replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          )} ریال');
      print('  Direction: ${transaction.direction == TransactionDirection.in_ ? "IN" : "OUT"}');
      print('  Date: ${transaction.date?.toString() ?? "N/A"}');
      print('  Bank: ${transaction.bankName}');
      print('');
    } else {
      print('Transaction ${i + 1}: Failed to parse\n');
    }
  }
}

