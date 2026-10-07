import 'package:amount_to_word/src/currency_config.dart';
import 'package:amount_to_word/src/language_enum.dart';
import 'package:amount_to_word/src/main_converter.dart';
import 'package:amount_to_word/src/number_format.dart';
import 'package:amount_to_word/src/utils/number_formatter.dart';

/// Convenience extensions for number-to-words conversion.
///
/// These are additive DX helpers. Existing [AmountToWords] APIs are unchanged.
extension AmountToWordNumX on num {
  /// Convert this number to words.
  ///
  /// ```dart
  /// 123.toWords(); // English by default
  /// 123.toWords(language: Language.fa);
  /// ```
  String toWords({Language language = Language.en}) {
    return AmountToWords(language).toWords(this);
  }

  /// Convert this amount to words with a currency.
  ///
  /// ```dart
  /// 12.5.toCurrency(currency: CurrencyConfig.usDollar);
  /// ```
  String toCurrency({
    Language language = Language.en,
    required CurrencyConfig currency,
  }) {
    return AmountToWords(language).convert(this, currency: currency);
  }

  /// Convert this number to mixed digits + scale words.
  String toMixed({
    Language language = Language.en,
    NumberFormatConfig? formatConfig,
  }) {
    return AmountToWords(language).toMixed(this, formatConfig: formatConfig);
  }

  /// Convert this amount to mixed format with currency.
  String toCurrencyMixed({
    Language language = Language.en,
    required CurrencyConfig currency,
    NumberFormatConfig? formatConfig,
  }) {
    return AmountToWords(language).convertToMixed(
      this,
      currency: currency,
      formatConfig: formatConfig,
    );
  }
}

/// Parse numeric strings (Latin, Persian, or Arabic-Indic digits) to words.
extension AmountToWordStringX on String {
  /// Convert a numeric string to words.
  ///
  /// Accepts Persian/Arabic-Indic digits. Throws [FormatException] if invalid.
  String toWords({Language language = Language.en}) {
    return _parseNum().toWords(language: language);
  }

  /// Convert a numeric string to currency words.
  String toCurrency({
    Language language = Language.en,
    required CurrencyConfig currency,
  }) {
    return _parseNum().toCurrency(language: language, currency: currency);
  }

  num _parseNum() {
    final latin = NumberFormatter.toLatinDigits(trim());
    final cleaned = latin.replaceAll(',', '');
    final value = num.tryParse(cleaned);
    if (value == null) {
      throw FormatException('Invalid numeric string: "$this"');
    }
    return value;
  }
}
