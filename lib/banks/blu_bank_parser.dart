import '../core/bank_parser.dart';
import '../core/transaction.dart';
import '../utils/text_utils.dart';
import '../utils/date_utils.dart';

/// Parser for BluBank (بلو بانک) SMS messages.
///
/// Supports various BluBank SMS formats including:
/// - Purchase transactions
/// - Withdrawal transactions
/// - Deposit/transfer transactions
/// - Balance inquiries
class BluBankParser implements BankParser {
  @override
  String get bankName => 'BluBank';

  @override
  bool canParse(String sms) {
    final normalized = normalizeWhitespace(sms.toLowerCase());

    // Check for BluBank identifiers
    final bluBankKeywords = [
      'بلو بانک',
      'blubank',
      'blu bank',
      'بلوبانک',
      'بلو', // Just "بلو" is also used
    ];

    return bluBankKeywords.any((keyword) => normalized.contains(keyword));
  }

  @override
  Transaction? parse(String sms) {
    if (!canParse(sms)) {
      return null;
    }

    try {
      final normalized = normalizeWhitespace(sms);
      final normalizedLower = normalized.toLowerCase();

      // Extract amount
      final amounts = extractAllAmounts(normalized);
      if (amounts.isEmpty) {
        throw const FormatException('No amount found in SMS');
      }

      // Determine transaction direction and type
      TransactionDirection direction;
      String type;

      // Check for direction keywords first (most reliable)
      if (_isOutgoing(normalizedLower)) {
        direction = TransactionDirection.out;
        // Determine type
        if (_isPurchase(normalizedLower)) {
          type = 'خرید';
        } else if (_isWithdrawal(normalizedLower)) {
          type = 'برداشت';
        } else if (_isTransfer(normalizedLower)) {
          type = 'انتقال';
        } else if (_isPayment(normalizedLower)) {
          type = 'پرداخت';
        } else {
          type = 'برداشت'; // Default for outgoing
        }
      } else if (_isIncoming(normalizedLower)) {
        direction = TransactionDirection.in_;
        // Determine type
        if (_isDeposit(normalizedLower)) {
          type = 'واریز';
        } else if (_isTransfer(normalizedLower) ||
            _isBoxTransfer(normalizedLower)) {
          type = 'واریز';
        } else {
          type = 'واریز'; // Default for incoming
        }
      } else {
        // Fallback: try to infer from transaction type keywords
        if (_isPurchase(normalizedLower)) {
          direction = TransactionDirection.out;
          type = 'خرید';
        } else if (_isWithdrawal(normalizedLower)) {
          direction = TransactionDirection.out;
          type = 'برداشت';
        } else if (_isDeposit(normalizedLower)) {
          direction = TransactionDirection.in_;
          type = 'واریز';
        } else if (_isTransfer(normalizedLower)) {
          // Determine direction based on keywords
          if (_isIncomingTransfer(normalizedLower)) {
            direction = TransactionDirection.in_;
            type = 'واریز';
          } else {
            direction = TransactionDirection.out;
            type = 'انتقال';
          }
        } else if (_isPayment(normalizedLower)) {
          direction = TransactionDirection.out;
          type = 'پرداخت';
        } else {
          // Default: try to infer from context
          direction = _inferDirection(normalizedLower);
          type = 'تراکنش';
        }
      }

      // Extract card mask
      final cardMask = _extractCardMask(normalized);

      // Filter amounts to exclude card numbers and reference numbers
      final filteredAmounts = _filterTransactionAmounts(normalized, amounts);

      // Extract reference number
      final reference = _extractReference(normalized);

      // Extract date
      final date = extractDate(normalized);

      // The main transaction amount is usually the first amount from filtered list
      final amount =
          filteredAmounts.isNotEmpty ? filteredAmounts[0] : amounts[0];

      return Transaction(
        amount: amount,
        type: type,
        cardMask: cardMask,
        balance: null, // Balance extraction disabled
        reference: reference,
        date: date,
        direction: direction,
        bankName: bankName,
        metadata: {
          'raw_sms': sms,
          'all_amounts': amounts,
        },
      );
    } catch (e) {
      throw FormatException('Failed to parse BluBank SMS: $e', sms);
    }
  }

  /// Checks if the transaction is a purchase.
  bool _isPurchase(String text) {
    final purchaseKeywords = [
      'خرید',
      'kharid',
      'purchase',
      'pos',
      'پرداخت با کارت',
      'پرداخت از کارت',
    ];
    return purchaseKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transaction is a withdrawal.
  bool _isWithdrawal(String text) {
    final withdrawalKeywords = [
      'برداشت',
      'bardasht',
      'withdrawal',
      'atm',
      'خروج وجه',
      'برداشت پول',
    ];
    return withdrawalKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transaction is a deposit.
  bool _isDeposit(String text) {
    final depositKeywords = [
      'واریز',
      'variz',
      'deposit',
      'افزایش موجودی',
      'واریز پول',
    ];
    return depositKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transaction is a transfer.
  bool _isTransfer(String text) {
    final transferKeywords = [
      'انتقال',
      'enteghal',
      'transfer',
      'حواله',
      'havaleh',
      'انتقال پل',
    ];
    return transferKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transaction is a box transfer.
  bool _isBoxTransfer(String text) {
    final boxKeywords = [
      'آن باکس',
      'باکس',
      'box',
    ];
    return boxKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transaction is outgoing (money left the account).
  bool _isOutgoing(String text) {
    final outgoingKeywords = [
      'از حساب شما پرید',
      'از حساب شما',
      'پرید',
    ];
    return outgoingKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transaction is incoming (money entered the account).
  bool _isIncoming(String text) {
    final incomingKeywords = [
      'به حساب شما نشست',
      'به حساب شما',
      'نشست',
      'از باکس خانه به حساب شما',
    ];
    return incomingKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transfer is incoming.
  bool _isIncomingTransfer(String text) {
    final incomingKeywords = [
      'واریز',
      'variz',
      'دریافت',
      'daryaft',
      'received',
    ];
    return incomingKeywords.any((keyword) => text.contains(keyword));
  }

  /// Checks if the transaction is a payment.
  bool _isPayment(String text) {
    final paymentKeywords = [
      'پرداخت',
      'pardakht',
      'payment',
      'پرداخت قبض',
      'پرداخت فیش',
    ];
    return paymentKeywords.any((keyword) => text.contains(keyword));
  }

  /// Infers transaction direction from context.
  TransactionDirection _inferDirection(String text) {
    // If we see keywords suggesting money coming in
    if (_isIncomingTransfer(text) || _isDeposit(text)) {
      return TransactionDirection.in_;
    }
    // Default to outgoing
    return TransactionDirection.out;
  }

  /// Extracts card mask from the SMS.
  ///
  /// Looks for patterns like:
  /// - "****1234"
  /// - "1234****5678"
  /// - "کارت ****1234"
  String? _extractCardMask(String text) {
    // Pattern for card masks: digits, asterisks, or a combination
    final cardPatterns = [
      RegExp(r'کارت\s*[:*]?\s*(\*{4}\d{4}|\d{4}\*{4}\d{4})',
          caseSensitive: false),
      RegExp(r'(\*{4}\d{4})'),
      RegExp(r'(\d{4}\*{4}\d{4})'),
      RegExp(r'card\s*[:*]?\s*(\*{4}\d{4}|\d{4}\*{4}\d{4})',
          caseSensitive: false),
    ];

    for (final pattern in cardPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1);
      }
    }

    return null;
  }

  /// Filters amounts to exclude card numbers and reference numbers.
  List<int> _filterTransactionAmounts(String text, List<int> amounts) {
    final filtered = <int>[];

    // Extract card mask and reference to exclude their numbers
    final cardMask = _extractCardMask(text);
    final reference = _extractReference(text);

    for (final amount in amounts) {
      // Skip if this amount is part of card mask (typically 4 digits)
      if (cardMask != null) {
        final cardDigits = cardMask.replaceAll('*', '');
        if (cardDigits.contains(amount.toString()) && amount < 10000) {
          continue;
        }
      }

      // Skip if this amount is part of reference (typically 6+ digits)
      if (reference != null &&
          reference.contains(amount.toString()) &&
          amount >= 100000) {
        continue;
      }

      // Keep amounts that are reasonable transaction amounts (100+ and not too large for reference)
      if (amount >= 100 && amount < 100000000000) {
        filtered.add(amount);
      }
    }

    return filtered;
  }

  /// Extracts reference/tracking number from the SMS.
  ///
  /// Looks for patterns like:
  /// - "کد پیگیری: 123456789"
  /// - "Ref: 123456789"
  /// - "کد: 123456789"
  String? _extractReference(String text) {
    final referencePatterns = [
      RegExp(r'کد\s*پیگیری\s*[:*]?\s*(\d+)', caseSensitive: false),
      RegExp(r'کد\s*[:*]?\s*(\d+)', caseSensitive: false),
      RegExp(r'ref\w*\s*[:*]?\s*(\d+)', caseSensitive: false),
      RegExp(r'tracking\s*[:*]?\s*(\d+)', caseSensitive: false),
      RegExp(r'شماره\s*تراکنش\s*[:*]?\s*(\d+)', caseSensitive: false),
    ];

    for (final pattern in referencePatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1);
      }
    }

    return null;
  }
}
