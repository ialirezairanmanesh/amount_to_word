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

  /// Scales up to میلیارد; larger values are folded (see [_convertGroups]).
  static const List<String> _scalesUpToMilliard = [
    '',
    'هزار',
    'میلیون',
    'میلیارد',
  ];

  /// Scales for remainder below میلیارد.
  static const List<String> _scalesBelowMilliard = [
    '',
    'هزار',
    'میلیون',
  ];

  /// ۱ میلیارد = ۱۰⁹
  static final BigInt _milliardUnit = BigInt.from(1000000000);

  /// ۱ تریلیون = ۱ همت = ۱۰¹²
  static final BigInt _trillionUnit = BigInt.from(1000000000000);

  /// Alias: ۱ همت = هزار میلیارد تومان (only with [CurrencyConfig.iranianToman]).
  static final BigInt _hematUnit = _trillionUnit;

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
        if (integerPart > 0) {
          final words = _integerToWordsInternal(
            integerPart,
            numberingSystem: numberingSystem,
            useHemat: _isToman(currency),
          );
          result = _withOptionalMainUnit(words, currency, integerPart);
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
    return _integerToWordsInternal(
      number,
      numberingSystem: numberingSystem,
      useHemat: false,
    );
  }

  String _integerToWordsInternal(
    int number, {
    required NumberingSystem numberingSystem,
    required bool useHemat,
  }) {
    if (number == 0) return _ones[0]!;
    if (number < 0) throw ArgumentError('Negative numbers are not supported');

    return _convertGroups(
      ScaleSplitter.groupsInt(number, numberingSystem),
      numberingSystem,
      useHemat: useHemat,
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
          useHemat: false,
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
    parts.add('$lastم');
    return parts.join(' ');
  }

  bool _isToman(CurrencyConfig currency) =>
      currency.code?.toUpperCase() == 'IRT';

  /// همت already means «هزار میلیارد تومان», so do not append تومان.
  String _withOptionalMainUnit(
    String words,
    CurrencyConfig currency,
    int count,
  ) {
    if (words.contains('همت')) return words;
    return '$words ${currency.getMainUnit(Language.fa, count: count)}';
  }

  String _convertGroups(
    List<int> groups,
    NumberingSystem system, {
    bool useHemat = false,
  }) {
    if (system == NumberingSystem.indian) {
      return _joinScaleGroups(groups, _indianScales);
    }
    // ≥ ۱۰¹²: تومان→همت؛ ≥ ۱۰¹⁵→N تریلیون؛ else→N میلیارد
    if (groups.length > 4) {
      if (useHemat) return _convertWithHematFold(groups);
      if (groups.length > 5) return _convertWithTrillionFold(groups);
      return _convertWithMilliardFold(groups);
    }
    return _joinScaleGroups(groups, _scalesUpToMilliard);
  }

  BigInt _totalFromGroups(List<int> groups) {
    var total = BigInt.zero;
    var place = BigInt.one;
    for (final group in groups) {
      total += BigInt.from(group) * place;
      place *= BigInt.from(1000);
    }
    return total;
  }

  String _foldIntoUnit(
    List<int> groups,
    BigInt unit,
    String unitWord, {
    required List<String> remainderScales,
  }) {
    final total = _totalFromGroups(groups);
    final count = total ~/ unit;
    final remainder = total % unit;
    final parts = <String>[];

    if (count > BigInt.zero) {
      final countWords = _joinScaleGroups(
        ScaleSplitter.groups(count, NumberingSystem.international),
        _scalesUpToMilliard,
      );
      parts.add('$countWords $unitWord');
    }

    if (remainder > BigInt.zero) {
      parts.add(
        _joinScaleGroups(
          ScaleSplitter.groups(remainder, NumberingSystem.international),
          remainderScales,
        ),
      );
    }

    return _joinWithConjunction(parts);
  }

  /// ۱۰¹²..۱۰¹⁵−۱ → «N میلیارد» (e.g. ۲٫۵×۱۰¹² → دو هزار و پانصد میلیارد).
  String _convertWithMilliardFold(List<int> groups) => _foldIntoUnit(
        groups,
        _milliardUnit,
        'میلیارد',
        remainderScales: _scalesBelowMilliard,
      );

  /// ≥ ۱۰¹⁵ → «N تریلیون» (تریلیون = ۱۰¹²), e.g. ۱۰¹⁵ → یک هزار تریلیون.
  String _convertWithTrillionFold(List<int> groups) => _foldIntoUnit(
        groups,
        _trillionUnit,
        'تریلیون',
        remainderScales: _scalesUpToMilliard,
      );

  /// تومان ۱۰¹²+ → «N همت» (e.g. ۱۰¹⁵ → یک هزار همت).
  String _convertWithHematFold(List<int> groups) => _foldIntoUnit(
        groups,
        _hematUnit,
        'همت',
        remainderScales: _scalesUpToMilliard,
      );

  String _joinScaleGroups(List<int> groups, List<String> scales) {
    final words = <String>[];

    for (var i = groups.length - 1; i >= 0; i--) {
      final group = groups[i];
      if (group == 0) continue;

      final groupWords = _convertThreeDigits(group);

      if (i > 0 && i < scales.length) {
        words.add('$groupWords ${scales[i]}');
      } else if (i > 0 && i >= scales.length) {
        // Beyond known scales: keep digits as three-digit words only.
        words.add(groupWords);
      } else {
        words.add(groupWords);
      }
    }

    return _joinWithConjunction(words);
  }

  String _joinWithConjunction(List<String> words) {
    if (words.length <= 1) return words.join(' ');
    final resultParts = <String>[];
    for (var i = 0; i < words.length; i++) {
      resultParts.add(words[i]);
      if (i < words.length - 1) {
        resultParts.add(conjunctionWord);
      }
    }
    return resultParts.join(' ');
  }

  /// Mixed form: تومان→همت؛ ≥۱۰¹⁵→تریلیون؛ ≥۱۰¹²→میلیارد.
  String _integerToMixedFolded(
    int number,
    NumberFormatConfig config, {
    required bool useHemat,
  }) {
    final trillionThreshold = _trillionUnit.toInt();
    final milliardThreshold = _milliardUnit.toInt();

    if (useHemat && number >= trillionThreshold) {
      return _mixedFoldIntoUnit(
        number,
        config,
        unit: trillionThreshold,
        unitWord: 'همت',
      );
    }

    // ≥ ۱۰¹⁵ → N تریلیون (۱۰¹⁵ = یک هزار تریلیون)
    if (number >= trillionThreshold * 1000) {
      return _mixedFoldIntoUnit(
        number,
        config,
        unit: trillionThreshold,
        unitWord: 'تریلیون',
      );
    }

    // ۱۰¹²..۱۰¹⁵−۱ → N میلیارد
    if (number >= trillionThreshold) {
      return _mixedFoldIntoUnit(
        number,
        config,
        unit: milliardThreshold,
        unitWord: 'میلیارد',
      );
    }

    return numberToMixedDefault(number, formatConfig: config);
  }

  String _mixedFoldIntoUnit(
    int number,
    NumberFormatConfig config, {
    required int unit,
    required String unitWord,
  }) {
    final count = number ~/ unit;
    final remainder = number % unit;
    final parts = <String>[
      '${numberToMixedDefault(count, formatConfig: config)} $unitWord',
    ];
    if (remainder > 0) {
      parts.add(numberToMixedDefault(remainder, formatConfig: config));
    }
    return _joinWithConjunction(parts);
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
        final config = formatConfig ?? NumberFormatConfig.mixed;
        final parts = splitNumber(abs);
        final integerPart = parts['integer'] as int;
        final decimalPart = parts['decimal'] as String?;

        var result = _integerToMixedFolded(
          integerPart,
          config,
          useHemat: false,
        );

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
        final config = formatConfig ?? NumberFormatConfig.mixed;
        if (currency == null) {
          return numberToMixed(abs, formatConfig: config);
        }

        final places =
            ConverterBase.decimalPlacesForSubUnit(currency.subUnitInMainUnit);
        final parts = splitNumber(
          abs,
          maxDecimalPlaces: places > 0 ? places : 2,
        );
        final integerPart = parts['integer'] as int;
        final decimalPart = parts['decimal'] as String?;

        var result = '';
        if (integerPart > 0) {
          final mixedAmount = _integerToMixedFolded(
            integerPart,
            config,
            useHemat: _isToman(currency),
          );
          result = _withOptionalMainUnit(mixedAmount, currency, integerPart);
        }

        if (decimalPart != null && decimalPart.isNotEmpty && places > 0) {
          final decimalValue =
              ConverterBase.decimalToSubUnitValue(decimalPart, places);
          if (decimalValue > 0) {
            final subUnit =
                currency.getSubUnit(Language.fa, count: decimalValue);
            if (subUnit != null) {
              final mixedDecimal = numberToMixedDefault(
                decimalValue,
                formatConfig: config,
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
          return '${NumberFormatter.toLanguageDigits('0', language)} ${currency.getMainUnit(Language.fa, count: 0)}';
        }
        return result;
      },
    );
  }
}
