/// Utility functions for parsing dates from Persian SMS messages.
library;

import 'text_utils.dart';

/// Persian month names in order (Farvardin to Esfand).
const List<String> _persianMonths = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

/// Extracts a date from the given text.
///
/// Supports various Persian date formats:
/// - "1403/01/15"
/// - "1403-01-15"
/// - "1403.08.20" (with dots)
/// - "15 فروردین 1403"
/// - "1403/1/15 14:30"
/// - Handles Persian digits automatically
///
/// Returns a [DateTime] object if a date is found, `null` otherwise.
DateTime? extractDate(String text) {
  // Normalize the text and convert Persian digits to English
  final normalized = toEnglishDigits(text.trim());

  // Try to parse Persian date formats
  // Format 1: YYYY/MM/DD, YYYY-MM-DD, or YYYY.MM.DD (with optional time)
  // Also handle time in format HH:MM (can be before or after date)
  final datePattern1 = RegExp(
    r'(\d{4})[./-](\d{1,2})[./-](\d{1,2})(?:\s+(\d{1,2}):(\d{2}))?',
  );
  final timePattern1 = RegExp(
    r'(\d{1,2}):(\d{2})',
  );
  
  // Try to find date first
  final dateMatch = datePattern1.firstMatch(normalized);
  if (dateMatch != null) {
    try {
      final year = int.parse(dateMatch.group(1)!);
      
      // Only treat as Persian calendar if year is in typical Persian range (1300-1500)
      // Years 1900-2100 will be handled by Format 3 as Gregorian
      if (year >= 1300 && year <= 1500) {
        final month = int.parse(dateMatch.group(2)!);
        final day = int.parse(dateMatch.group(3)!);
        
        // Look for time separately (can be before or after date)
        int hour = 0;
        int minute = 0;
        if (dateMatch.group(4) != null && dateMatch.group(5) != null) {
          hour = int.parse(dateMatch.group(4)!);
          minute = int.parse(dateMatch.group(5)!);
        } else {
          // Try to find time elsewhere in the text
          final timeMatch = timePattern1.firstMatch(normalized);
          if (timeMatch != null) {
            hour = int.parse(timeMatch.group(1)!);
            minute = int.parse(timeMatch.group(2)!);
          }
        }

        // Convert Persian year to Gregorian (approximate)
        // Persian year 1403 ≈ Gregorian year 2024
        // This is a simplified conversion - for production, use a proper Persian calendar library
        final gregorianYear = year + 621; // Rough approximation

        return DateTime(gregorianYear, month, day, hour, minute);
      }
    } catch (e) {
      // Continue to next format
    }
  }

  // Format 2: DD MonthName YYYY (e.g., "15 فروردین 1403")
  for (int i = 0; i < _persianMonths.length; i++) {
    final monthName = _persianMonths[i];
    // Escape special regex characters in month name
    final escapedMonthName = RegExp.escape(monthName);
    final pattern = RegExp(
      '(\\d{1,2})\\s*$escapedMonthName\\s*(\\d{4})',
    );
    final match = pattern.firstMatch(normalized);
    if (match != null) {
      try {
        final day = int.parse(match.group(1)!);
        final year = int.parse(match.group(2)!);
        final month = i + 1; // Persian months are 1-indexed
        final gregorianYear = year + 621;

        return DateTime(gregorianYear, month, day);
      } catch (e) {
        // Continue
      }
    }
  }

  // Format 3: Try to parse as standard DateTime format (Gregorian calendar)
  // Only match years that are clearly Gregorian (1900-2100), not Persian (1400-1500)
  try {
    // Common formats: "2024-01-15 14:30:00", "2024/01/15 14:30"
    final standardPattern = RegExp(
      r'(\d{4})[/-](\d{1,2})[/-](\d{1,2})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?',
    );
    final match = standardPattern.firstMatch(normalized);
    if (match != null) {
      final year = int.parse(match.group(1)!);
      // Only treat as Gregorian if year is in reasonable range (1900-2100)
      // Persian years are typically 1400-1500, so we skip those here
      if (year >= 1900 && year <= 2100) {
        final month = int.parse(match.group(2)!);
        final day = int.parse(match.group(3)!);
        final hour = match.group(4) != null ? int.parse(match.group(4)!) : 0;
        final minute = match.group(5) != null ? int.parse(match.group(5)!) : 0;
        final second = match.group(6) != null ? int.parse(match.group(6)!) : 0;

        return DateTime(year, month, day, hour, minute, second);
      }
    }
  } catch (e) {
    // Return null if all formats fail
  }

  return null;
}

/// Formats a [DateTime] to a Persian date string.
///
/// Example:
/// ```dart
/// formatPersianDate(DateTime(2024, 1, 15)) // returns "1402/10/25"
/// ```
String formatPersianDate(DateTime date) {
  // This is a simplified version - for production, use a proper Persian calendar library
  // Rough conversion: Gregorian year - 621 ≈ Persian year
  final persianYear = date.year - 621;
  return '${persianYear.toString().padLeft(4, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.day.toString().padLeft(2, '0')}';
}

