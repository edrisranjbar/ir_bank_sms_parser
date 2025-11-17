# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2024-01-XX

### Added
- Initial release of `ir_bank_sms_parser`
- `Transaction` model for unified transaction representation
- `BankParser` abstract interface for bank-specific parsers
- `BluBankParser` implementation for بلو بانک (BluBank)
- Utility functions for text processing:
  - `toEnglishDigits()` - Convert Persian digits to English
  - `normalizeWhitespace()` - Normalize whitespace in text
  - `removeWhitespace()` - Remove all whitespace
  - `extractAmount()` - Extract amount from text
  - `extractAllAmounts()` - Extract all amounts from text
- Utility functions for date processing:
  - `extractDate()` - Extract date from various formats
  - `formatPersianDate()` - Format DateTime to Persian date
- `ParserRegistry` for automatic bank detection
- Comprehensive test suite
- Full documentation and examples

