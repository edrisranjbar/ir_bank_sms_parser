import '../core/transaction.dart';

/// Abstract base class for all bank SMS parsers.
///
/// Each bank should implement this interface to parse their specific SMS format.
abstract class BankParser {
  /// The name of the bank (e.g., "BluBank", "Melli", "Saderat").
  String get bankName;

  /// Checks if the given SMS message can be parsed by this parser.
  ///
  /// Returns `true` if the SMS appears to be from this bank, `false` otherwise.
  bool canParse(String sms);

  /// Parses the SMS message and extracts transaction information.
  ///
  /// Returns a [Transaction] object if parsing is successful, `null` otherwise.
  ///
  /// Throws [FormatException] if the SMS format is invalid or cannot be parsed.
  Transaction? parse(String sms);
}

