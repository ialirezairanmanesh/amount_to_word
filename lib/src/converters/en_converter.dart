import 'package:amount_to_word/amount_to_word.dart';

/// English number to words converter
class EnConverter extends ConverterBase {
  @override
  Language get language => Language.en;

  @override
  String get conjunctionWord => 'and';

  @override
  String get negativeWord => 'minus';

  @override
  String get onlyWord => 'only';

  static const Map<int, String> _ones = {
    0: 'zero',
    1: 'one',
    2: 'two',
    3: 'three',
    4: 'four',
    5: 'five',
    6: 'six',
    7: 'seven',
    8: 'eight',
    9: 'nine',
  };

  static const Map<int, String> _teens = {
    10: 'ten',
    11: 'eleven',
    12: 'twelve',
    13: 'thirteen',
    14: 'fourteen',
    15: 'fifteen',
    16: 'sixteen',
    17: 'seventeen',
    18: 'eighteen',
    19: 'nineteen',
  };

  static const Map<int, String> _tens = {
    20: 'twenty',
    30: 'thirty',
    40: 'forty',
    50: 'fifty',
    60: 'sixty',
    70: 'seventy',
    80: 'eighty',
    90: 'ninety',
  };

  static const List<String> _internationalScales = [
    '', // units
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

  static const List<String> _indianScales = [
    '', // units
    'thousand',
    'lakh',
    'crore',
    'arab',
    'kharab',
    'neel',
    'padma',
    'shankh',
  ];

  static const Map<String, String> _ordinalOnes = {
    'zero': 'zeroth',
    'one': 'first',
    'two': 'second',
    'three': 'third',
    'four': 'fourth',
    'five': 'fifth',
    'six': 'sixth',
    'seven': 'seventh',
    'eight': 'eighth',
    'nine': 'ninth',
  };

  static const Map<String, String> _ordinalTeens = {
    'ten': 'tenth',
    'eleven': 'eleventh',
    'twelve': 'twelfth',
    'thirteen': 'thirteenth',
    'fourteen': 'fourteenth',
    'fifteen': 'fifteenth',
    'sixteen': 'sixteenth',
    'seventeen': 'seventeenth',
    'eighteen': 'eighteenth',
    'nineteen': 'nineteenth',
  };

  static const Map<String, String> _ordinalTens = {
    'twenty': 'twentieth',
    'thirty': 'thirtieth',
    'forty': 'fortieth',
    'fifty': 'fiftieth',
    'sixty': 'sixtieth',
    'seventy': 'seventieth',
    'eighty': 'eightieth',
    'ninety': 'ninetieth',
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

        final mainUnit = currency.getMainUnit(Language.en, count: integerPart);
        if (integerPart > 0) {
          result =
              '${integerToWords(integerPart, numberingSystem: numberingSystem)} $mainUnit';
        }

        if (decimalPart != null && decimalPart.isNotEmpty && places > 0) {
          final decimalValue =
              ConverterBase.decimalToSubUnitValue(decimalPart, places);
          if (decimalValue > 0) {
            final subUnit =
                currency.getSubUnit(Language.en, count: decimalValue);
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
          return 'zero ${currency.getMainUnit(Language.en, count: 0)}';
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
    if (number == 0) return 'zeroth';

    final cardinal = integerToWords(number);
    return _toOrdinalForm(cardinal);
  }

  String _toOrdinalForm(String cardinal) {
    // Hyphenated compound: twenty-one → twenty-first
    if (cardinal.contains('-')) {
      final parts = cardinal.split('-');
      final last = parts.removeLast();
      parts.add(_ordinalizeSimple(last));
      return parts.join('-');
    }

    final words = cardinal.split(' ');
    if (words.length == 1) {
      return _ordinalizeSimple(words.first);
    }
    words[words.length - 1] = _ordinalizeSimple(words.last);
    return words.join(' ');
  }

  String _ordinalizeSimple(String word) {
    if (_ordinalOnes.containsKey(word)) return _ordinalOnes[word]!;
    if (_ordinalTeens.containsKey(word)) return _ordinalTeens[word]!;
    if (_ordinalTens.containsKey(word)) return _ordinalTens[word]!;
    if (word.endsWith('y')) {
      return '${word.substring(0, word.length - 1)}ieth';
    }
    return '${word}th';
  }

  String _convertGroups(List<int> groups, NumberingSystem system) {
    final scales = system == NumberingSystem.indian
        ? _indianScales
        : _internationalScales;
    final words = <String>[];

    for (var i = groups.length - 1; i >= 0; i--) {
      final group = groups[i];
      if (group == 0) continue;

      final groupWords = _convertThreeDigits(group);

      if (i > 0 && i < scales.length) {
        words.add('$groupWords ${scales[i]}');
      } else if (i == 0) {
        words.add(groupWords);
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
      words.add('${_ones[hundreds]} hundred');
    }

    final remainder = number % 100;

    if (remainder >= 10 && remainder <= 19) {
      words.add(_teens[remainder]!);
    } else {
      final tens = remainder ~/ 10;
      if (tens > 0) {
        final ones = remainder % 10;
        if (ones > 0) {
          words.add('${_tens[tens * 10]}-${_ones[ones]}');
        } else {
          words.add(_tens[tens * 10]!);
        }
      } else {
        final ones = remainder % 10;
        if (ones > 0) {
          words.add(_ones[ones]!);
        }
      }
    }

    return words.join(' ');
  }

  @override
  String decimalToWords(String decimalPart) {
    if (decimalPart.isEmpty) return '';

    // Legacy ≤2 places: pad value to 2 digits but keep original length for unit
    // (e.g. 10.5 → "fifty tenths") — locked by existing tests.
    if (decimalPart.length <= 2) {
      final paddedDecimal = decimalPart.padRight(2, '0').substring(0, 2);
      final decimalValue = int.parse(paddedDecimal);
      if (decimalValue == 0) return '';
      final words = integerToWords(decimalValue);
      final unit = decimalPart.length == 1
          ? (decimalValue == 1 ? 'tenth' : 'tenths')
          : (decimalValue == 1 ? 'hundredth' : 'hundredths');
      return '$words $unit';
    }

    final limited =
        decimalPart.length > 3 ? decimalPart.substring(0, 3) : decimalPart;
    final decimalValue = int.parse(limited);
    if (decimalValue == 0) return '';
    final words = integerToWords(decimalValue);
    final unit = decimalValue == 1 ? 'thousandth' : 'thousandths';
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
