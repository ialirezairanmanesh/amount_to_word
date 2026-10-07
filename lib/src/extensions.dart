import 'package:amount_to_word/src/currency_config.dart';
import 'package:amount_to_word/src/language_enum.dart';
import 'package:amount_to_word/src/main_converter.dart';
import 'package:amount_to_word/src/number_format.dart';
import 'package:amount_to_word/src/utils/numeric_string_parser.dart';

/// Convenience extensions for number-to-words conversion.
///
/// These are additive DX helpers. Existing [AmountToWords] APIs are unchanged.
extension AmountToWordNumX on num {
  /// Convert this number to words.
  ///
  /// ```dart
  /// 123.toWords(); // English by default
  /// 123.toWords(language: Language.fa);
  /// (-5).toWords(allowNegative: true); // "minus five"
  /// ```
  String toWords({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
  }) {
    return AmountToWords(language).toWords(
      this,
      numberingSystem: numberingSystem,
      allowNegative: allowNegative,
      decimalPlaces: decimalPlaces,
    );
  }

  /// Convert this amount to words with a currency.
  String toCurrency({
    Language language = Language.en,
    required CurrencyConfig currency,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
    String? prefix,
    String? suffix,
    bool only = false,
    bool ignoreZeroCurrency = false,
  }) {
    return AmountToWords(language).convert(
      this,
      currency: currency,
      numberingSystem: numberingSystem,
      allowNegative: allowNegative,
      decimalPlaces: decimalPlaces,
      prefix: prefix,
      suffix: suffix,
      only: only,
      ignoreZeroCurrency: ignoreZeroCurrency,
    );
  }

  /// Convert this number to mixed digits + scale words.
  String toMixed({
    Language language = Language.en,
    NumberFormatConfig? formatConfig,
    bool allowNegative = false,
  }) {
    return AmountToWords(language).toMixed(
      this,
      formatConfig: formatConfig,
      allowNegative: allowNegative,
    );
  }

  /// Convert this amount to mixed format with currency.
  String toCurrencyMixed({
    Language language = Language.en,
    required CurrencyConfig currency,
    NumberFormatConfig? formatConfig,
    bool allowNegative = false,
    bool ignoreZeroCurrency = false,
  }) {
    return AmountToWords(language).convertToMixed(
      this,
      currency: currency,
      formatConfig: formatConfig,
      allowNegative: allowNegative,
      ignoreZeroCurrency: ignoreZeroCurrency,
    );
  }
}

/// Ordinal conversion for integers.
extension AmountToWordIntX on int {
  /// Convert this integer to ordinal words.
  ///
  /// ```dart
  /// 1.toOrdinal(); // "first"
  /// 21.toOrdinal(language: Language.fa); // "بیست و یکم"
  /// ```
  String toOrdinal({Language language = Language.en}) {
    return AmountToWords(language).toOrdinal(this);
  }
}

/// BigInt → words (additive; does not change [num] APIs).
extension AmountToWordBigIntX on BigInt {
  /// Convert this [BigInt] to words.
  String toWords({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
  }) {
    return AmountToWords(language).toWordsBigInt(
      this,
      numberingSystem: numberingSystem,
      allowNegative: allowNegative,
    );
  }
}

/// Parse numeric strings (Latin, Persian, or Arabic-Indic digits) to words.
extension AmountToWordStringX on String {
  /// Convert a numeric string to words.
  ///
  /// Accepts Persian/Arabic-Indic digits, `+`/`-`, spaces/underscores/commas
  /// as thousand separators, and European `1.234,56` decimals.
  /// Throws [FormatException] if invalid.
  String toWords({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
  }) {
    final parsed = NumericStringParser.parse(this);
    if (parsed.isNegative && !allowNegative) {
      throw ArgumentError('Negative numbers are not supported');
    }
    return AmountToWords(language).toWords(
      parsed.asNum,
      numberingSystem: numberingSystem,
      allowNegative: allowNegative,
      decimalPlaces: decimalPlaces ?? parsed.decimalDigits?.length,
    );
  }

  /// Convert a numeric string to currency words.
  String toCurrency({
    Language language = Language.en,
    required CurrencyConfig currency,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
    String? prefix,
    String? suffix,
    bool only = false,
    bool ignoreZeroCurrency = false,
  }) {
    final parsed = NumericStringParser.parse(this);
    if (parsed.isNegative && !allowNegative) {
      throw ArgumentError('Negative numbers are not supported');
    }
    return AmountToWords(language).convert(
      parsed.asNum,
      currency: currency,
      numberingSystem: numberingSystem,
      allowNegative: allowNegative,
      // Currency decimal width comes from subUnitInMainUnit unless overridden
      decimalPlaces: decimalPlaces,
      prefix: prefix,
      suffix: suffix,
      only: only,
      ignoreZeroCurrency: ignoreZeroCurrency,
    );
  }

  /// Convert a large integer string to words via [BigInt].
  String toWordsBigInt({
    Language language = Language.en,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
  }) {
    final parsed = NumericStringParser.parse(this);
    if (parsed.decimalDigits != null) {
      throw FormatException('Invalid integer string: "$this"');
    }
    return parsed.asBigInt.toWords(
      language: language,
      numberingSystem: numberingSystem,
      allowNegative: allowNegative,
    );
  }
}
