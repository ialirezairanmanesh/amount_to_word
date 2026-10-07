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
  String toWords({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    return AmountToWords(language).toWords(
      this,
      numberingSystem: numberingSystem,
    );
  }

  /// Convert this amount to words with a currency.
  ///
  /// ```dart
  /// 12.5.toCurrency(currency: CurrencyConfig.usDollar);
  /// ```
  String toCurrency({
    Language language = Language.en,
    required CurrencyConfig currency,
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    return AmountToWords(language).convert(
      this,
      currency: currency,
      numberingSystem: numberingSystem,
    );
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

/// BigInt → words (additive; does not change [num] APIs).
extension AmountToWordBigIntX on BigInt {
  /// Convert this [BigInt] to words.
  ///
  /// ```dart
  /// BigInt.from(100000).toWords(numberingSystem: NumberingSystem.indian);
  /// // "one lakh"
  /// ```
  String toWords({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    return AmountToWords(language).toWordsBigInt(
      this,
      numberingSystem: numberingSystem,
    );
  }
}

/// Parse numeric strings (Latin, Persian, or Arabic-Indic digits) to words.
extension AmountToWordStringX on String {
  /// Convert a numeric string to words.
  ///
  /// Accepts Persian/Arabic-Indic digits. Throws [FormatException] if invalid.
  String toWords({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    return _parseNum().toWords(
      language: language,
      numberingSystem: numberingSystem,
    );
  }

  /// Convert a numeric string to currency words.
  String toCurrency({
    Language language = Language.en,
    required CurrencyConfig currency,
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    return _parseNum().toCurrency(
      language: language,
      currency: currency,
      numberingSystem: numberingSystem,
    );
  }

  /// Convert a large integer string to words via [BigInt].
  String toWordsBigInt({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    final latin = NumberFormatter.toLatinDigits(trim());
    final cleaned = latin.replaceAll(',', '');
    BigInt value;
    try {
      value = BigInt.parse(cleaned);
    } catch (_) {
      throw FormatException('Invalid integer string: "$this"');
    }
    return value.toWords(
      language: language,
      numberingSystem: numberingSystem,
    );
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
