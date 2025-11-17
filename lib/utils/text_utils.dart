/// Utility functions for text processing, especially for Persian/Farsi text.
library;

/// Converts Persian (Farsi) digits to English digits.
///
/// Example:
/// ```dart
/// toEnglishDigits('۱۲۳۴') // returns '1234'
/// ```
String toEnglishDigits(String text) {
  const persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

  String result = text;
  for (int i = 0; i < persianDigits.length; i++) {
    result = result.replaceAll(persianDigits[i], englishDigits[i]);
  }
  return result;
}

/// Normalizes whitespace in the given text.
///
/// - Removes leading and trailing whitespace
/// - Replaces multiple consecutive whitespace characters with a single space
/// - Handles various Unicode whitespace characters
///
/// Example:
/// ```dart
/// normalizeWhitespace('  hello   world  ') // returns 'hello world'
/// ```
String normalizeWhitespace(String text) {
  return text
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'[\u200C\u200D\u200E\u200F\u202A-\u202E]'), '');
}

/// Removes all whitespace from the given text.
///
/// Example:
/// ```dart
/// removeWhitespace('hello world') // returns 'helloworld'
/// ```
String removeWhitespace(String text) {
  return text.replaceAll(RegExp(r'\s+'), '');
}

/// Extracts the first amount found in the text.
///
/// Looks for patterns like:
/// - "1,000,000 ریال"
/// - "1.000.000 تومان"
/// - "1000000"
///
/// Returns the amount in Rials, or `null` if no amount is found.
int? extractAmount(String text) {
  // Normalize the text first
  String normalized = toEnglishDigits(text);
  normalized = removeWhitespace(normalized);

  // Try to match amounts with separators first (more specific)
  // Also match 3+ digit numbers without separators
  final formattedPattern = RegExp(
    r'(\d{1,3}(?:[.,]\d{3})+|\d{3,})',
  );

  final match = formattedPattern.firstMatch(normalized);
  if (match == null) return null;

  String amountStr = match.group(1)!;
  // Remove separators
  amountStr = amountStr.replaceAll(RegExp(r'[.,]'), '');

  try {
    return int.parse(amountStr);
  } catch (e) {
    return null;
  }
}

/// Extracts all amounts found in the text.
///
/// Returns a list of amounts in Rials, in the order they appear in the text.
List<int> extractAllAmounts(String text) {
  String normalized = toEnglishDigits(text);
  normalized = removeWhitespace(normalized);

  // Try to match amounts with separators first (more specific)
  // Also match 3+ digit numbers without separators
  final formattedPattern = RegExp(
    r'(\d{1,3}(?:[.,]\d{3})+|\d{3,})',
  );

  final matches = formattedPattern.allMatches(normalized);
  final amounts = <int>[];

  for (final match in matches) {
    String amountStr = match.group(1)!;
    amountStr = amountStr.replaceAll(RegExp(r'[.,]'), '');

    try {
      final amount = int.parse(amountStr);
      // Only add if it's a reasonable amount (at least 3 digits or formatted)
      // Avoid matching card numbers (typically 4 digits after asterisks)
      if (amount >= 100) {
        amounts.add(amount);
      }
    } catch (e) {
      // Skip invalid amounts
    }
  }

  return amounts;
}

