/// A Dart package for parsing Iranian bank SMS messages.
///
/// This package provides a unified interface for extracting transaction
/// information from SMS messages sent by various Iranian banks.
///
/// ## Usage
///
/// ```dart
/// import 'package:ir_bank_sms_parser/ir_bank_sms_parser.dart';
///
/// final parser = BluBankParser();
/// final sms = 'بلو بانک\nخرید ۱۰۰,۰۰۰ ریال\nکارت ****1234\nموجودی: ۵,۰۰۰,۰۰۰';
/// final transaction = parser.parse(sms);
/// print(transaction?.amount); // 100000
/// ```
library ir_bank_sms_parser;

// Core exports
export 'core/transaction.dart';
export 'core/bank_parser.dart';

// Bank parsers
export 'banks/blu_bank_parser.dart';

// Utilities
export 'utils/text_utils.dart';
export 'utils/date_utils.dart';

// Registry
export 'core/parser_registry.dart';

