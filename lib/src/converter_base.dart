import 'dart:math' as math;

import 'package:amount_to_word/src/language_enum.dart';

import 'currency_config.dart';
import 'number_format.dart';
import 'utils/number_formatter.dart';
import 'utils/scale_splitter.dart';

/// Base class for number to words converters
abstract class ConverterBase {
  /// Language of this converter
  Language get language;

  /// Convert number to words without currency
  String numberToWords(
    num number, {
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
  });

  /// Convert amount to words with currency
  String amountToWords(
    num amount, {
    CurrencyConfig? currency,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
    bool ignoreZeroCurrency = false,
  });

  /// Convert number to mixed format (digits + words)
  /// Example: 2566 -> "۲ هزار و ۵۶۶" (Persian), "2 thousand 566" (English)
  String numberToMixed(
    num number, {
    NumberFormatConfig? formatConfig,
    bool allowNegative = false,
  });

  /// Convert amount to mixed format with currency
  String amountToMixed(
    num amount, {
    CurrencyConfig? currency,
    NumberFormatConfig? formatConfig,
    bool allowNegative = false,
    bool ignoreZeroCurrency = false,
  });

  /// Convert integer part to words
  String integerToWords(
    int number, {
    NumberingSystem numberingSystem = NumberingSystem.international,
  });

  /// Convert a [BigInt] integer to words (new API; does not alter [num] paths).
  String integerToWordsBigInt(
    BigInt number, {
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
  });

  /// Convert integer to ordinal words (1 → first / اول / …).
  String integerToOrdinal(int number);

  /// Convert decimal part to words
  String decimalToWords(String decimalPart);

  /// Get conjunction word (e.g., 'و' in Persian, 'and' in English)
  String get conjunctionWord;

  /// Word used before negative amounts when [allowNegative] is true.
  String get negativeWord;

  /// Invoice "only" suffix word (e.g. English "only", Persian "فقط").
  String get onlyWord;

  /// Validate if number is within supported range
  bool isValidNumber(num number) {
    return number >= 0 && number < 1000000000000000; // Up to quadrillion
  }

  /// Validate BigInt range (allows larger values than [isValidNumber])
  bool isValidBigInt(BigInt number) {
    // Up to 10^30 − 1 (covers indian shankh / international nonillion-ish)
    return number >= BigInt.zero && number < BigInt.from(10).pow(30);
  }

  /// Number of decimal digits implied by [subUnitInMainUnit] (100 → 2, 1000 → 3).
  static int decimalPlacesForSubUnit(int subUnitInMainUnit) {
    if (subUnitInMainUnit <= 1) return 0;
    return math.max(0, (math.log(subUnitInMainUnit) / math.ln10).round());
  }

  /// Shared negative handling for cardinal conversion.
  String withOptionalNegative(
    num number, {
    required bool allowNegative,
    required String Function(num absolute) convertAbsolute,
  }) {
    if (number < 0) {
      if (!allowNegative) {
        throw ArgumentError('Negative numbers are not supported');
      }
      return '$negativeWord ${convertAbsolute(-number)}';
    }
    return convertAbsolute(number);
  }

  /// Shared negative handling for [BigInt].
  String withOptionalNegativeBigInt(
    BigInt number, {
    required bool allowNegative,
    required String Function(BigInt absolute) convertAbsolute,
  }) {
    if (number < BigInt.zero) {
      if (!allowNegative) {
        throw ArgumentError('Negative numbers are not supported');
      }
      return '$negativeWord ${convertAbsolute(-number)}';
    }
    return convertAbsolute(number);
  }

  /// Split number into integer and decimal parts.
  ///
  /// [maxDecimalPlaces] defaults to 2. Extra digits are truncated (same as
  /// 2.0.x) so existing outputs stay stable. Floating-point noise and
  /// scientific notation are normalized first without changing short
  /// decimals like `10.5`.
  Map<String, dynamic> splitNumber(num number, {int? maxDecimalPlaces}) {
    final maxPlaces = maxDecimalPlaces ?? 2;
    final str = _stableNumberString(number.abs());
    final parts = str.split('.');

    final integerPart = int.parse(parts[0]);
    String? decimalPart;

    if (parts.length > 1) {
      decimalPart = parts[1];

      if (decimalPart.length > maxPlaces) {
        decimalPart = decimalPart.substring(0, maxPlaces);
      }

      if (decimalPart.replaceAll('0', '').isEmpty) {
        decimalPart = null;
      }
    }

    return {'integer': integerPart, 'decimal': decimalPart};
  }

  /// Normalize double/int string form (handles scientific + float noise).
  static String _stableNumberString(num number) {
    var s = number.toString();
    if (s.contains('e') || s.contains('E')) {
      s = number.toStringAsFixed(12);
      s = s.replaceFirst(RegExp(r'0+$'), '');
      s = s.replaceFirst(RegExp(r'\.$'), '');
      if (s.isEmpty) s = '0';
      return s;
    }
    if (s.contains('.')) {
      final dec = s.split('.')[1];
      if (dec.length > 10) {
        s = number.toStringAsFixed(10);
        s = s.replaceFirst(RegExp(r'0+$'), '');
        s = s.replaceFirst(RegExp(r'\.$'), '');
      }
    }
    return s;
  }

  /// Scale fractional digits to an integer sub-unit count.
  static int decimalToSubUnitValue(String decimalPart, int places) {
    if (places <= 0) return 0;
    var digits = decimalPart;
    if (digits.length > places) {
      digits = digits.substring(0, places);
    }
    return int.parse(digits.padRight(places, '0').substring(0, places));
  }

  /// Default implementation for mixed format
  /// Can be overridden by specific converters for better optimization
  String numberToMixedDefault(num number, {NumberFormatConfig? formatConfig}) {
    final config = formatConfig ?? NumberFormatConfig.mixed;
    final parts = splitNumber(number);
    final integerPart = parts['integer'] as int;
    final decimalPart = parts['decimal'] as String?;

    // Convert integer part to mixed format
    String result = _integerToMixed(integerPart, config);

    // Add decimal part if exists
    if (decimalPart != null && decimalPart.isNotEmpty) {
      final decimalValue = int.parse(decimalPart);
      if (decimalValue > 0) {
        final decimalWords = decimalToWords(decimalPart);
        if (result.isNotEmpty) {
          result += ' $conjunctionWord $decimalWords';
        } else {
          result = decimalWords;
        }
      }
    }

    return result.isEmpty
        ? NumberFormatter.toLanguageDigits('0', language)
        : result;
  }

  /// Convert integer to mixed format (digits + words for large units)
  String _integerToMixed(int number, NumberFormatConfig config) {
    if (number == 0) {
      return NumberFormatter.toLanguageDigits('0', language);
    }

    // Always use mixed format regardless of threshold
    return _createMixedRepresentation(number, config.numberingSystem);
  }

  /// Create mixed representation like "۲ هزار و ۵۶۶"
  String _createMixedRepresentation(int number, NumberingSystem system) {
    final groupValues = ScaleSplitter.groupsInt(number, system);
    final groups = <String>[];
    final scales = _getScaleWords(system);

    for (var groupIndex = 0; groupIndex < groupValues.length; groupIndex++) {
      final groupValue = groupValues[groupIndex];
      if (groupValue == 0) continue;

      var groupStr = NumberFormatter.toLanguageDigits(
        groupValue.toString(),
        language,
      );

      if (groupIndex > 0 && groupIndex < scales.length) {
        groupStr += ' ${scales[groupIndex]}';
      }
      groups.add(groupStr);
    }

    if (groups.isEmpty) {
      return NumberFormatter.toLanguageDigits('0', language);
    }

    // Reverse and join groups
    if (groups.length > 1) {
      final reversed = groups.reversed.toList();
      // EN / TR / ES mixed format: no conjunction between major groups
      if (language == Language.en ||
          language == Language.tr ||
          language == Language.es) {
        return reversed.join(' ');
      } else {
        // Persian / Arabic / Hindi: use conjunction word between groups
        final result = <String>[];
        for (int i = 0; i < reversed.length; i++) {
          result.add(reversed[i]);
          if (i < reversed.length - 1) {
            result.add(conjunctionWord);
          }
        }
        return result.join(' ');
      }
    } else {
      return groups.first;
    }
  }

  /// Get scale words for current language (thousand, million, etc.)
  List<String> _getScaleWords(NumberingSystem system) {
    if (system == NumberingSystem.indian) {
      switch (language) {
        case Language.fa:
          return ['', 'هزار', 'لک', 'کرور', 'عرب', 'کهرب', 'نیل', 'پدم', 'شنک'];
        case Language.en:
          return [
            '',
            'thousand',
            'lakh',
            'crore',
            'arab',
            'kharab',
            'neel',
            'padma',
            'shankh',
          ];
        case Language.tr:
          return [
            '',
            'bin',
            'lakh',
            'crore',
            'arab',
            'kharab',
            'neel',
            'padma',
            'shankh',
          ];
        case Language.ar:
          return [
            '',
            'ألف',
            'لاك',
            'كرور',
            'عرب',
            'كهراب',
            'نيل',
            'بادما',
            'شانك',
          ];
        case Language.es:
          return [
            '',
            'mil',
            'lakh',
            'crore',
            'arab',
            'kharab',
            'neel',
            'padma',
            'shankh',
          ];
        case Language.hi:
          return [
            '',
            'हज़ार',
            'लाख',
            'करोड़',
            'अरब',
            'खरब',
            'नील',
            'पद्म',
            'शंख',
          ];
      }
    }

    switch (language) {
      case Language.fa:
        // همت is تومان-only (FaConverter); plain/mixed use هزار میلیارد.
        return ['', 'هزار', 'میلیون', 'میلیارد', 'هزار میلیارد', 'بیلیارد'];
      case Language.en:
        return [
          '',
          'thousand',
          'million',
          'billion',
          'trillion',
          'quadrillion',
          'quintillion',
          'sextillion',
          'septillion',
          'octillion',
        ];
      case Language.tr:
        return [
          '',
          'bin',
          'milyon',
          'milyar',
          'trilyon',
          'katrilyon',
          'kentilyon',
          'sekstilyon',
        ];
      case Language.ar:
        return [
          '',
          'ألف',
          'مليون',
          'مليار',
          'تريليون',
          'كوادريليون',
          'كوينتيليون',
        ];
      case Language.es:
        return [
          '',
          'mil',
          'millón',
          'mil millones',
          'billón',
          'mil billones',
          'trillón',
        ];
      case Language.hi:
        return ['', 'हज़ार', 'मिलियन', 'अरब', 'खरब', 'नील', 'पद्म', 'शंख'];
    }
  }

  /// Default implementation for amount to mixed format
  String amountToMixedDefault(
    num amount, {
    CurrencyConfig? currency,
    NumberFormatConfig? formatConfig,
    bool ignoreZeroCurrency = false,
  }) {
    if (currency == null) {
      return numberToMixedDefault(amount, formatConfig: formatConfig);
    }

    final places = decimalPlacesForSubUnit(currency.subUnitInMainUnit);
    final parts = splitNumber(
      amount,
      maxDecimalPlaces: places > 0 ? places : 2,
    );
    final integerPart = parts['integer'] as int;
    final decimalPart = parts['decimal'] as String?;

    String result = '';

    // Main unit with mixed format
    final mainUnit = currency.getMainUnit(language, count: integerPart);
    if (integerPart > 0) {
      final mixedAmount = _integerToMixed(
        integerPart,
        formatConfig ?? NumberFormatConfig.mixed,
      );
      result = '$mixedAmount $mainUnit';
    }

    // Sub unit if exists
    if (decimalPart != null && decimalPart.isNotEmpty && places > 0) {
      final decimalValue = decimalToSubUnitValue(decimalPart, places);
      if (decimalValue > 0) {
        final subUnit = currency.getSubUnit(language, count: decimalValue);
        if (subUnit != null) {
          final mixedDecimal = _integerToMixed(
            decimalValue,
            formatConfig ?? NumberFormatConfig.mixed,
          );
          if (result.isNotEmpty) {
            result += ' $conjunctionWord ';
          }
          result += '$mixedDecimal $subUnit';
        }
      }
    }

    if (result.isEmpty) {
      if (ignoreZeroCurrency) return '';
      return '${NumberFormatter.toLanguageDigits('0', language)} $mainUnit';
    }
    return result;
  }
}
