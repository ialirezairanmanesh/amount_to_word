import 'package:amount_to_word/amount_to_word.dart';

/// Turkish number to words converter
class TrConverter extends ConverterBase {
  @override
  Language get language => Language.tr;

  @override
  String get conjunctionWord => 've';

  @override
  String get negativeWord => 'eksi';

  @override
  String get onlyWord => 'sadece';

  static const Map<int, String> _ones = {
    0: 'sıfır',
    1: 'bir',
    2: 'iki',
    3: 'üç',
    4: 'dört',
    5: 'beş',
    6: 'altı',
    7: 'yedi',
    8: 'sekiz',
    9: 'dokuz',
  };

  static const Map<int, String> _teens = {
    10: 'on',
    11: 'on bir',
    12: 'on iki',
    13: 'on üç',
    14: 'on dört',
    15: 'on beş',
    16: 'on altı',
    17: 'on yedi',
    18: 'on sekiz',
    19: 'on dokuz',
  };

  static const Map<int, String> _tens = {
    20: 'yirmi',
    30: 'otuz',
    40: 'kırk',
    50: 'elli',
    60: 'altmış',
    70: 'yetmiş',
    80: 'seksen',
    90: 'doksan',
  };

  static const Map<int, String> _hundreds = {
    100: 'yüz',
    200: 'iki yüz',
    300: 'üç yüz',
    400: 'dört yüz',
    500: 'beş yüz',
    600: 'altı yüz',
    700: 'yedi yüz',
    800: 'sekiz yüz',
    900: 'dokuz yüz',
  };

  static const List<String> _internationalScales = [
    '',
    'bin',
    'milyon',
    'milyar',
    'trilyon',
    'katrilyon',
  ];

  static const List<String> _indianScales = [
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

  static const Map<int, String> _ordinalSpecial = {
    1: 'birinci',
    2: 'ikinci',
    3: 'üçüncü',
    4: 'dördüncü',
    5: 'beşinci',
    6: 'altıncı',
    7: 'yedinci',
    8: 'sekizinci',
    9: 'dokuzuncu',
    10: 'onuncu',
    20: 'yirminci',
    30: 'otuzuncu',
    40: 'kırkıncı',
    50: 'ellinci',
    60: 'altmışıncı',
    70: 'yetmişinci',
    80: 'sekseninci',
    90: 'doksanıncı',
    100: 'yüzüncü',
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
        final mainUnit = currency.getMainUnit(Language.tr, count: integerPart);
        if (integerPart > 0) {
          result =
              '${integerToWords(integerPart, numberingSystem: numberingSystem)} $mainUnit';
        }

        if (decimalPart != null && decimalPart.isNotEmpty && places > 0) {
          final decimalValue =
              ConverterBase.decimalToSubUnitValue(decimalPart, places);
          if (decimalValue > 0) {
            final subUnit =
                currency.getSubUnit(Language.tr, count: decimalValue);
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
          return 'sıfır ${currency.getMainUnit(Language.tr, count: 0)}';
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
    if (number == 0) return 'sıfırıncı';
    if (_ordinalSpecial.containsKey(number)) {
      return _ordinalSpecial[number]!;
    }

    // Compound: convert cardinal then ordinalize last word via vowel harmony
    final cardinal = integerToWords(number);
    final parts = cardinal.split(' ');
    final last = parts.removeLast();
    parts.add(_ordinalSuffixFor(last));
    return parts.join(' ');
  }

  String _ordinalSuffixFor(String word) {
    // Known whole-word overrides
    for (final entry in _ordinalSpecial.entries) {
      if (integerToWords(entry.key) == word) return entry.value;
    }

    // Vowel harmony: last vowel determines -inci / -ıncı / -uncu / -üncü
    const frontUnrounded = {'e', 'i'};
    const backUnrounded = {'a', 'ı'};
    const frontRounded = {'ö', 'ü'};
    const backRounded = {'o', 'u'};

    String? lastVowel;
    for (var i = word.length - 1; i >= 0; i--) {
      final ch = word[i];
      if ('aeıioöuü'.contains(ch)) {
        lastVowel = ch;
        break;
      }
    }

    if (lastVowel == null) return '${word}inci';
    if (frontUnrounded.contains(lastVowel)) return '${word}inci';
    if (backUnrounded.contains(lastVowel)) return '${word}ıncı';
    if (frontRounded.contains(lastVowel)) return '${word}üncü';
    if (backRounded.contains(lastVowel)) return '${word}uncu';
    return '${word}inci';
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
        if (system == NumberingSystem.international && group == 1 && i == 1) {
          words.add(scales[i]);
        } else {
          words.add('$groupWords ${scales[i]}');
        }
      } else {
        words.add(groupWords);
      }
    }

    return words.join(' ');
  }

  String _convertThreeDigits(int number) {
    if (number == 0) return '';
    if (number > 999) throw ArgumentError('Number must be less than 1000');

    final words = <String>[];

    final hundreds = number ~/ 100;
    if (hundreds > 0) {
      if (hundreds == 1) {
        words.add('yüz');
      } else {
        words.add(_hundreds[hundreds * 100]!);
      }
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

    return words.join(' ');
  }

  @override
  String decimalToWords(String decimalPart) {
    if (decimalPart.isEmpty) return '';

    if (decimalPart.length <= 2) {
      final paddedDecimal = decimalPart.padRight(2, '0').substring(0, 2);
      final decimalValue = int.parse(paddedDecimal);
      if (decimalValue == 0) return '';
      final words = integerToWords(decimalValue);
      final unit = decimalPart.length == 1 ? 'onda' : 'yüzde';
      return '$words $unit';
    }

    final limited =
        decimalPart.length > 3 ? decimalPart.substring(0, 3) : decimalPart;
    final decimalValue = int.parse(limited);
    if (decimalValue == 0) return '';
    return '${integerToWords(decimalValue)} binde';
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
