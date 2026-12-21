import 'package:amount_to_word/amount_to_word.dart';

/// Arabic number to words converter (Modern Standard Arabic)
class ArConverter extends ConverterBase {
  @override
  Language get language => Language.ar;

  @override
  String get conjunctionWord => 'و';

  @override
  String get negativeWord => 'سالب';

  @override
  String get onlyWord => 'فقط';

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

  /// Masculine ordinals (definite form) for common values.
  static const Map<int, String> _ordinalSpecial = {
    1: 'الأول',
    2: 'الثاني',
    3: 'الثالث',
    4: 'الرابع',
    5: 'الخامس',
    6: 'السادس',
    7: 'السابع',
    8: 'الثامن',
    9: 'التاسع',
    10: 'العاشر',
    11: 'الحادي عشر',
    12: 'الثاني عشر',
    13: 'الثالث عشر',
    14: 'الرابع عشر',
    15: 'الخامس عشر',
    16: 'السادس عشر',
    17: 'السابع عشر',
    18: 'الثامن عشر',
    19: 'التاسع عشر',
    20: 'العشرون',
    30: 'الثلاثون',
    40: 'الأربعون',
    50: 'الخمسون',
    60: 'الستون',
    70: 'السبعون',
    80: 'الثمانون',
    90: 'التسعون',
    100: 'المائة',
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
        final mainUnit = currency.getMainUnit(Language.ar, count: integerPart);
        if (integerPart > 0) {
          result = _countedUnit(
            integerPart,
            mainUnit,
            currency.arabicMainForms,
            numberingSystem,
          );
        }

        if (decimalPart != null &&
            decimalPart.isNotEmpty &&
            currency.hasSubUnit &&
            places > 0) {
          final decimalValue =
              ConverterBase.decimalToSubUnitValue(decimalPart, places);
          if (decimalValue > 0) {
            final subUnit =
                currency.getSubUnit(Language.ar, count: decimalValue);
            if (subUnit != null) {
              if (result.isNotEmpty) {
                result += ' $conjunctionWord ';
              }
              result += _countedUnit(
                decimalValue,
                subUnit,
                currency.arabicSubForms,
                NumberingSystem.international,
              );
            }
          }
        }

        if (result.isEmpty) {
          if (ignoreZeroCurrency) return '';
          return 'صفر ${currency.getMainUnit(Language.ar, count: 0)}';
        }
        return result;
      },
    );
  }

  /// Number followed by its currency [unit]. With Arabic [forms], 1 and 2
  /// follow Arabic usage: `دينار ليبي واحد` and `ديناران ليبيان`.
  String _countedUnit(
    int count,
    String unit,
    ArabicUnitForms? forms,
    NumberingSystem numberingSystem,
  ) {
    if (forms != null) {
      if (count == 1) return '${forms.singular} ${_ones[1]}';
      if (count == 2) return forms.dual;
    }
    return '${integerToWords(count, numberingSystem: numberingSystem)} $unit';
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
    if (number == 0) return 'الصفر';
    if (_ordinalSpecial.containsKey(number)) {
      return _ordinalSpecial[number]!;
    }

    // 21–99 compound ordinals
    if (number > 20 && number < 100) {
      final ones = number % 10;
      final tens = number - ones;
      if (ones == 0) return _ordinalSpecial[tens]!;
      final onesOrd = ones == 1 ? 'الحادي' : _ordinalSpecial[ones]!;
      return '$onesOrd و${_ordinalSpecial[tens]!}';
    }

    // Larger: prefix ال to cardinal (pragmatic fallback)
    final cardinal = integerToWords(number);
    if (cardinal.startsWith('ال')) return cardinal;
    return 'ال$cardinal';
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

  String _scalePhrase(
    int group,
    int scaleIndex,
    List<String> scales,
    NumberingSystem system,
  ) {
    final scale = scales[scaleIndex];

    if (system == NumberingSystem.international && scaleIndex == 1) {
      if (group == 1) return 'ألف';
      if (group == 2) return 'ألفان';
      if (group >= 3 && group <= 10) {
        return '${_convertThreeDigits(group)} آلاف';
      }
      return '${_convertThreeDigits(group)} ألف';
    }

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

    if (decimalPart.length <= 2) {
      final paddedDecimal = decimalPart.padRight(2, '0').substring(0, 2);
      final decimalValue = int.parse(paddedDecimal);
      if (decimalValue == 0) return '';
      final words = integerToWords(decimalValue);
      final unit = decimalPart.length == 1
          ? (decimalValue == 1 ? 'عشر' : 'أعشار')
          : (decimalValue == 1 ? 'جزء من مائة' : 'جزء من مائة');
      return '$words $unit';
    }

    final limited =
        decimalPart.length > 3 ? decimalPart.substring(0, 3) : decimalPart;
    final decimalValue = int.parse(limited);
    if (decimalValue == 0) return '';
    return '${integerToWords(decimalValue)} جزء من ألف';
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
