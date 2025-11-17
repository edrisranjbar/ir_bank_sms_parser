import 'bank_parser.dart';
import 'transaction.dart';
import '../banks/blu_bank_parser.dart';

/// A registry that manages all available bank parsers.
///
/// This class provides a convenient way to automatically detect and parse
/// SMS messages from any supported bank.
class ParserRegistry {
  final List<BankParser> _parsers;

  /// Creates a new [ParserRegistry] with all available parsers.
  ParserRegistry() : _parsers = [
    BluBankParser(),
    // Add more parsers here as they are implemented
  ];

  /// Creates a new [ParserRegistry] with custom parsers.
  ParserRegistry.custom(this._parsers);

  /// Finds the appropriate parser for the given SMS message.
  ///
  /// Returns the first parser that can parse the SMS, or `null` if no parser
  /// is found.
  BankParser? findParser(String sms) {
    for (final parser in _parsers) {
      if (parser.canParse(sms)) {
        return parser;
      }
    }
    return null;
  }

  /// Attempts to parse the SMS using any available parser.
  ///
  /// Returns the parsed [Transaction] if successful, `null` otherwise.
  ///
  /// Throws [FormatException] if the SMS format is invalid.
  Transaction? parse(String sms) {
    final parser = findParser(sms);
    if (parser == null) {
      return null;
    }
    return parser.parse(sms);
  }

  /// Returns all registered parsers.
  List<BankParser> get parsers => List.unmodifiable(_parsers);
}

