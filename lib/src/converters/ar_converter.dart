import 'package:amount_to_word/amount_to_word.dart';

/// Arabic number to words converter (Modern Standard Arabic)
class ArConverter extends ConverterBase {
  @override
  Language get language => Language.ar;

  @override
  String get conjunctionWord => 'و';

  static const Map<int, String> _ones = {
    0: 'صفر',
    1: 'واحد',
    2: 'اثنان',
    3: 'ثلاثة',
    4: 'أربعة',
    5: 'خمسة',
    6: 'ستة',
    7: 'سبعة',
    8: 'ثمانية',
    9: 'تسعة',
  };

  static const Map<int, String> _teens = {
    10: 'عشرة',
    11: 'أحد عشر',
    12: 'اثنا عشر',
    13: 'ثلاثة عشر',
    14: 'أربعة عشر',
    15: 'خمسة عشر',
    16: 'ستة عشر',
    17: 'سبعة عشر',
    18: 'ثمانية عشر',
    19: 'تسعة عشر',
  };

  static const Map<int, String> _tens = {
    20: 'عشرون',
    30: 'ثلاثون',
    40: 'أربعون',
    50: 'خمسون',
    60: 'ستون',
    70: 'سبعون',
    80: 'ثمانون',
    90: 'تسعون',
  };

  static const Map<int, String> _hundreds = {
    100: 'مائة',
    200: 'مئتان',
    300: 'ثلاثمائة',
    400: 'أربعمائة',
    500: 'خمسمائة',
    600: 'ستمائة',
    700: 'سبعمائة',
    800: 'ثمانمائة',
    900: 'تسعمائة',
  };

  static const List<String> _internationalScales = [
    '',
    'ألف',
    'مليون',
    'مليار',
    'تريليون',
    'كوادريليون',
  ];

  static const List<String> _indianScales = [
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

  @override
  String numberToWords(
    num number, {
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    if (number < 0) {
      throw ArgumentError('Negative numbers are not supported');
    }
    if (!isValidNumber(number)) {
      return '';
    }

    if (number == 0) return _ones[0]!;

    final parts = splitNumber(number);
    final integerPart = parts['integer'] as int;
    final decimalPart = parts['decimal'] as String?;

    String result = integerToWords(
      integerPart,
      numberingSystem: numberingSystem,
    );

    if (decimalPart != null && decimalPart.isNotEmpty) {
      final decimalWords = decimalToWords(decimalPart);
      if (decimalWords.isNotEmpty) {
        result += ' $conjunctionWord $decimalWords';
      }
    }

    return result;
  }

  @override
  String amountToWords(
    num amount, {
    CurrencyConfig? currency,
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    if (amount < 0) {
      throw ArgumentError('Negative numbers are not supported');
    }
    if (!isValidNumber(amount)) {
      return '';
    }

    if (currency == null) {
      return numberToWords(amount, numberingSystem: numberingSystem);
    }

    final parts = splitNumber(amount);
    final integerPart = parts['integer'] as int;
    final decimalPart = parts['decimal'] as String?;

    String result = '';

    final mainUnit = currency.getMainUnit(Language.ar, count: integerPart);
    if (integerPart > 0) {
      result =
          '${integerToWords(integerPart, numberingSystem: numberingSystem)} $mainUnit';
    }

    if (decimalPart != null && decimalPart.isNotEmpty && currency.hasSubUnit) {
      final precision = _decimalDigitsForCurrency(currency);
      final padded =
          decimalPart.padRight(precision, '0').substring(0, precision);
      final decimalValue = int.parse(padded);
      if (decimalValue > 0) {
        final subUnit = currency.getSubUnit(Language.ar, count: decimalValue);
        if (subUnit != null) {
          final decimalWords = integerToWords(decimalValue);
          if (result.isNotEmpty) {
            result += ' $conjunctionWord ';
          }
          result += '$decimalWords $subUnit';
        }
      }
    }

    return result.isEmpty
        ? 'صفر ${currency.getMainUnit(Language.ar, count: 0)}'
        : result;
  }

  int _decimalDigitsForCurrency(CurrencyConfig currency) {
    // Approximate digit count from subUnitInMainUnit (100 -> 2, 1000 -> 3)
    var ratio = currency.subUnitInMainUnit;
    var digits = 0;
    while (ratio > 1) {
      ratio ~/= 10;
      digits++;
    }
    return digits == 0 ? 2 : digits;
  }

  @override
  String integerToWords(
    int number, {
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    if (number == 0) return _ones[0]!;
    if (number < 0) throw ArgumentError('Negative numbers are not supported');
    return _convertGroups(
      ScaleSplitter.groupsInt(number, numberingSystem),
      numberingSystem,
    );
  }

  @override
  String integerToWordsBigInt(
    BigInt number, {
    NumberingSystem numberingSystem = NumberingSystem.international,
  }) {
    if (number < BigInt.zero) {
      throw ArgumentError('Negative numbers are not supported');
    }
    if (!isValidBigInt(number)) return '';
    if (number == BigInt.zero) return _ones[0]!;

    return _convertGroups(
      ScaleSplitter.groups(number, numberingSystem),
      numberingSystem,
    );
  }

  String _convertGroups(List<int> groups, NumberingSystem system) {
    final scales =
        system == NumberingSystem.indian ? _indianScales : _internationalScales;
    final words = <String>[];

    for (var i = groups.length - 1; i >= 0; i--) {
      final group = groups[i];
      if (group == 0) continue;

      if (i == 0) {
        words.add(_convertThreeDigits(group));
      } else if (i < scales.length) {
        words.add(_scalePhrase(group, i, scales, system));
      } else {
        words.add(_convertThreeDigits(group));
      }
    }

    return words.join(' $conjunctionWord ');
  }

  /// Build "ألف / ألفان / ثلاثة آلاف / أحد عشر ألف" style phrases
  String _scalePhrase(
    int group,
    int scaleIndex,
    List<String> scales,
    NumberingSystem system,
  ) {
    final scale = scales[scaleIndex];

    // Dual/plural grammar for international thousands only
    if (system == NumberingSystem.international && scaleIndex == 1) {
      if (group == 1) return 'ألف';
      if (group == 2) return 'ألفان';
      if (group >= 3 && group <= 10) {
        return '${_convertThreeDigits(group)} آلاف';
      }
      return '${_convertThreeDigits(group)} ألف';
    }

    // Million / billion / indian scales / ...
    if (group == 1) return scale;
    if (group == 2) return 'اثنان $scale';
    return '${_convertThreeDigits(group)} $scale';
  }

  String _convertThreeDigits(int number) {
    if (number == 0) return '';
    if (number > 999) throw ArgumentError('Number must be less than 1000');

    final parts = <String>[];

    final hundreds = number ~/ 100;
    if (hundreds > 0) {
      parts.add(_hundreds[hundreds * 100]!);
    }

    final remainder = number % 100;
    if (remainder > 0) {
      parts.add(_convertTwoDigits(remainder));
    }

    return parts.join(' $conjunctionWord ');
  }

  /// Arabic: ones before tens for 21–99 (واحد وعشرون)
  String _convertTwoDigits(int number) {
    if (number < 10) return _ones[number]!;
    if (number <= 19) return _teens[number]!;

    final tens = (number ~/ 10) * 10;
    final ones = number % 10;
    if (ones == 0) return _tens[tens]!;
    return '${_ones[ones]} $conjunctionWord ${_tens[tens]}';
  }

  @override
  String decimalToWords(String decimalPart) {
    if (decimalPart.isEmpty) return '';

    final paddedDecimal = decimalPart.padRight(2, '0').substring(0, 2);
    final decimalValue = int.parse(paddedDecimal);
    if (decimalValue == 0) return '';

    final words = integerToWords(decimalValue);
    final unit = decimalPart.length == 1
        ? (decimalValue == 1 ? 'عشر' : 'أعشار')
        : (decimalValue == 1 ? 'جزء من مائة' : 'جزء من مائة');

    return '$words $unit';
  }

  @override
  String numberToMixed(num number, {NumberFormatConfig? formatConfig}) {
    if (number < 0) {
      throw ArgumentError('Negative numbers are not supported');
    }
    if (!isValidNumber(number)) {
      return '';
    }
    return numberToMixedDefault(number, formatConfig: formatConfig);
  }

  @override
  String amountToMixed(
    num amount, {
    CurrencyConfig? currency,
    NumberFormatConfig? formatConfig,
  }) {
    if (amount < 0) {
      throw ArgumentError('Negative numbers are not supported');
    }
    if (!isValidNumber(amount)) {
      return '';
    }
    return amountToMixedDefault(
      amount,
      currency: currency,
      formatConfig: formatConfig,
    );
  }
}
