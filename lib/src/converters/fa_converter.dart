import 'package:amount_to_word/amount_to_word.dart';

/// Persian number to words converter
class FaConverter extends ConverterBase {
  @override
  Language get language => Language.fa;

  @override
  String get conjunctionWord => 'و';

  @override
  String get negativeWord => 'منفی';

  @override
  String get onlyWord => 'فقط';

  static const Map<int, String> _ones = {
    0: 'صفر',
    1: 'یک',
    2: 'دو',
    3: 'سه',
    4: 'چهار',
    5: 'پنج',
    6: 'شش',
    7: 'هفت',
    8: 'هشت',
    9: 'نه',
  };

  static const Map<int, String> _teens = {
    10: 'ده',
    11: 'یازده',
    12: 'دوازده',
    13: 'سیزده',
    14: 'چهارده',
    15: 'پانزده',
    16: 'شانزده',
    17: 'هفده',
    18: 'هجده',
    19: 'نوزده',
  };

  static const Map<int, String> _tens = {
    20: 'بیست',
    30: 'سی',
    40: 'چهل',
    50: 'پنجاه',
    60: 'شصت',
    70: 'هفتاد',
    80: 'هشتاد',
    90: 'نود',
  };

  static const Map<int, String> _hundreds = {
    100: 'صد',
    200: 'دویست',
    300: 'سیصد',
    400: 'چهارصد',
    500: 'پانصد',
    600: 'ششصد',
    700: 'هفتصد',
    800: 'هشتصد',
    900: 'نهصد',
  };

  static const List<String> _internationalScales = [
    '',
    'هزار',
    'میلیون',
    'میلیارد',
    'همت',
    'بیلیارد',
  ];

  static const List<String> _indianScales = [
    '',
    'هزار',
    'لک',
    'کرور',
    'عرب',
    'کهرب',
    'نیل',
    'پدم',
    'شنک',
  ];

  static const Map<int, String> _ordinalSpecial = {
    1: 'اول',
    2: 'دوم',
    3: 'سوم',
  };

  @override
  String numberToWords(
    num number, {
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
  }) {
    return withOptionalNegative(
      number,
      allowNegative: allowNegative,
      convertAbsolute: (abs) {
        if (!isValidNumber(abs)) return '';
        if (abs == 0) return _ones[0]!;

        final parts = splitNumber(abs, maxDecimalPlaces: decimalPlaces);
        final integerPart = parts['integer'] as int;
        final decimalPart = parts['decimal'] as String?;

        var result = integerToWords(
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
      },
    );
  }

  @override
  String amountToWords(
    num amount, {
    CurrencyConfig? currency,
    NumberingSystem numberingSystem = NumberingSystem.international,
    bool allowNegative = false,
    int? decimalPlaces,
    bool ignoreZeroCurrency = false,
  }) {
    return withOptionalNegative(
      amount,
      allowNegative: allowNegative,
      convertAbsolute: (abs) {
        if (!isValidNumber(abs)) return '';

        if (currency == null) {
          return numberToWords(
            abs,
            numberingSystem: numberingSystem,
            decimalPlaces: decimalPlaces,
          );
        }

        final places = decimalPlaces ??
            ConverterBase.decimalPlacesForSubUnit(currency.subUnitInMainUnit);
        final parts = splitNumber(
          abs,
          maxDecimalPlaces: places > 0 ? places : 2,
        );
        final integerPart = parts['integer'] as int;
        final decimalPart = parts['decimal'] as String?;

        var result = '';
        final mainUnit = currency.getMainUnit(Language.fa, count: integerPart);
        if (integerPart > 0) {
          result =
              '${integerToWords(integerPart, numberingSystem: numberingSystem)} $mainUnit';
        }

        if (decimalPart != null && decimalPart.isNotEmpty && places > 0) {
          final decimalValue =
              ConverterBase.decimalToSubUnitValue(decimalPart, places);
          if (decimalValue > 0) {
            final subUnit =
                currency.getSubUnit(Language.fa, count: decimalValue);
            if (subUnit != null) {
              final decimalWords = integerToWords(decimalValue);
              if (result.isNotEmpty) {
                result += ' $conjunctionWord ';
              }
              result += '$decimalWords $subUnit';
            }
          }
        }

        if (result.isEmpty) {
          if (ignoreZeroCurrency) return '';
          return 'صفر ${currency.getMainUnit(Language.fa, count: 0)}';
        }
        return result;
      },
    );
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
    bool allowNegative = false,
  }) {
    return withOptionalNegativeBigInt(
      number,
      allowNegative: allowNegative,
      convertAbsolute: (abs) {
        if (!isValidBigInt(abs)) return '';
        if (abs == BigInt.zero) return _ones[0]!;
        return _convertGroups(
          ScaleSplitter.groups(abs, numberingSystem),
          numberingSystem,
        );
      },
    );
  }

  @override
  String integerToOrdinal(int number) {
    if (number < 0) {
      throw ArgumentError('Negative ordinals are not supported');
    }
    if (number == 0) return 'صفرم';
    if (_ordinalSpecial.containsKey(number)) {
      return _ordinalSpecial[number]!;
    }

    final cardinal = integerToWords(number);
    // Ordinalize last token: بیست و پنج → بیست و پنجم
    final parts = cardinal.split(' ');
    final last = parts.removeLast();
    parts.add('${last}م');
    return parts.join(' ');
  }

  String _convertGroups(List<int> groups, NumberingSystem system) {
    final scales =
        system == NumberingSystem.indian ? _indianScales : _internationalScales;
    final words = <String>[];

    for (var i = groups.length - 1; i >= 0; i--) {
      final group = groups[i];
      if (group == 0) continue;

      final groupWords = _convertThreeDigits(group);

      if (i > 0 && i < scales.length) {
        words.add('$groupWords ${scales[i]}');
      } else {
        words.add(groupWords);
      }
    }

    if (words.length > 1) {
      final resultParts = <String>[];
      for (var i = 0; i < words.length; i++) {
        resultParts.add(words[i]);
        if (i < words.length - 1) {
          resultParts.add(conjunctionWord);
        }
      }
      return resultParts.join(' ');
    }
    return words.join(' ');
  }

  String _convertThreeDigits(int number) {
    if (number == 0) return '';
    if (number > 999) throw ArgumentError('Number must be less than 1000');

    final words = <String>[];

    final hundreds = number ~/ 100;
    if (hundreds > 0) {
      words.add(_hundreds[hundreds * 100]!);
    }

    final remainder = number % 100;

    if (remainder >= 10 && remainder <= 19) {
      words.add(_teens[remainder]!);
    } else {
      final tens = remainder ~/ 10;
      if (tens > 0) {
        words.add(_tens[tens * 10]!);
      }
      final ones = remainder % 10;
      if (ones > 0) {
        words.add(_ones[ones]!);
      }
    }

    if (words.length > 1) {
      final result = <String>[];
      for (int i = 0; i < words.length; i++) {
        result.add(words[i]);
        if (i < words.length - 1) {
          result.add(conjunctionWord);
        }
      }
      return result.join(' ');
    }
    return words.join(' ');
  }

  @override
  String decimalToWords(String decimalPart) {
    if (decimalPart.isEmpty) return '';

    final limited =
        decimalPart.length > 3 ? decimalPart.substring(0, 3) : decimalPart;
    final decimalValue = int.parse(limited);
    if (decimalValue == 0) return '';

    final words = integerToWords(decimalValue);

    final String unit;
    switch (limited.length) {
      case 1:
        unit = 'دهم';
        break;
      case 2:
        unit = 'صدم';
        break;
      case 3:
        unit = 'هزارم';
        break;
      default:
        unit = 'صدم';
    }

    return '$words $unit';
  }

  @override
  String numberToMixed(
    num number, {
    NumberFormatConfig? formatConfig,
    bool allowNegative = false,
  }) {
    return withOptionalNegative(
      number,
      allowNegative: allowNegative,
      convertAbsolute: (abs) {
        if (!isValidNumber(abs)) return '';
        return numberToMixedDefault(abs, formatConfig: formatConfig);
      },
    );
  }

  @override
  String amountToMixed(
    num amount, {
    CurrencyConfig? currency,
    NumberFormatConfig? formatConfig,
    bool allowNegative = false,
    bool ignoreZeroCurrency = false,
  }) {
    return withOptionalNegative(
      amount,
      allowNegative: allowNegative,
      convertAbsolute: (abs) {
        if (!isValidNumber(abs)) return '';
        return amountToMixedDefault(
          abs,
          currency: currency,
          formatConfig: formatConfig,
          ignoreZeroCurrency: ignoreZeroCurrency,
        );
      },
    );
  }
}
