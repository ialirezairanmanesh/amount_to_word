import 'package:amount_to_word/amount_to_word.dart';

/// Spanish number to words converter (Latin American / international Spanish)
class EsConverter extends ConverterBase {
  @override
  Language get language => Language.es;

  @override
  String get conjunctionWord => 'y';

  @override
  String get negativeWord => 'menos';

  @override
  String get onlyWord => 'solo';

  /// Currency amounts prefer "con" before the fractional unit.
  static const String _currencyConjunction = 'con';

  static const Map<int, String> _ones = {
    0: 'cero',
    1: 'uno',
    2: 'dos',
    3: 'tres',
    4: 'cuatro',
    5: 'cinco',
    6: 'seis',
    7: 'siete',
    8: 'ocho',
    9: 'nueve',
  };

  static const Map<int, String> _teens = {
    10: 'diez',
    11: 'once',
    12: 'doce',
    13: 'trece',
    14: 'catorce',
    15: 'quince',
    16: 'dieciséis',
    17: 'diecisiete',
    18: 'dieciocho',
    19: 'diecinueve',
  };

  static const Map<int, String> _tens = {
    20: 'veinte',
    30: 'treinta',
    40: 'cuarenta',
    50: 'cincuenta',
    60: 'sesenta',
    70: 'setenta',
    80: 'ochenta',
    90: 'noventa',
  };

  static const Map<int, String> _twenties = {
    21: 'veintiuno',
    22: 'veintidós',
    23: 'veintitrés',
    24: 'veinticuatro',
    25: 'veinticinco',
    26: 'veintiséis',
    27: 'veintisiete',
    28: 'veintiocho',
    29: 'veintinueve',
  };

  static const Map<int, String> _hundreds = {
    100: 'ciento',
    200: 'doscientos',
    300: 'trescientos',
    400: 'cuatrocientos',
    500: 'quinientos',
    600: 'seiscientos',
    700: 'setecientos',
    800: 'ochocientos',
    900: 'novecientos',
  };

  /// International short-scale names commonly used in finance apps.
  static const List<String> _internationalScalesSingular = [
    '',
    'mil',
    'millón',
    'mil millones',
    'billón',
    'mil billones',
    'trillón',
    'mil trillones',
    'cuatrillón',
  ];

  static const List<String> _internationalScalesPlural = [
    '',
    'mil',
    'millones',
    'mil millones',
    'billones',
    'mil billones',
    'trillones',
    'mil trillones',
    'cuatrillones',
  ];

  static const List<String> _indianScales = [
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

  static const Map<int, String> _ordinalSpecial = {
    0: 'cero',
    1: 'primero',
    2: 'segundo',
    3: 'tercero',
    4: 'cuarto',
    5: 'quinto',
    6: 'sexto',
    7: 'séptimo',
    8: 'octavo',
    9: 'noveno',
    10: 'décimo',
    11: 'undécimo',
    12: 'duodécimo',
    13: 'decimotercero',
    14: 'decimocuarto',
    15: 'decimoquinto',
    16: 'decimosexto',
    17: 'decimoséptimo',
    18: 'decimoctavo',
    19: 'decimonoveno',
    20: 'vigésimo',
    30: 'trigésimo',
    40: 'cuadragésimo',
    50: 'quincuagésimo',
    60: 'sexagésimo',
    70: 'septuagésimo',
    80: 'octogésimo',
    90: 'nonagésimo',
    100: 'centésimo',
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

        final places =
            decimalPlaces ??
            ConverterBase.decimalPlacesForSubUnit(currency.subUnitInMainUnit);
        final parts = splitNumber(
          abs,
          maxDecimalPlaces: places > 0 ? places : 2,
        );
        final integerPart = parts['integer'] as int;
        final decimalPart = parts['decimal'] as String?;

        var result = '';

        final mainUnit = currency.getMainUnit(Language.es, count: integerPart);
        if (integerPart > 0) {
          final words = _apocopeForUnit(
            integerToWords(integerPart, numberingSystem: numberingSystem),
            mainUnit,
          );
          result = '$words $mainUnit';
        }

        if (decimalPart != null && decimalPart.isNotEmpty && places > 0) {
          final decimalValue = ConverterBase.decimalToSubUnitValue(
            decimalPart,
            places,
          );
          if (decimalValue > 0) {
            final subUnit = currency.getSubUnit(
              Language.es,
              count: decimalValue,
            );
            if (subUnit != null) {
              final decimalWords = _apocopeForUnit(
                integerToWords(decimalValue),
                subUnit,
              );
              if (result.isNotEmpty) {
                result += ' $_currencyConjunction ';
              }
              result += '$decimalWords $subUnit';
            }
          }
        }

        if (result.isEmpty) {
          if (ignoreZeroCurrency) return '';
          return 'cero ${currency.getMainUnit(Language.es, count: 0)}';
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
    if (_ordinalSpecial.containsKey(number)) {
      return _ordinalSpecial[number]!;
    }

    if (number < 100) {
      final tens = (number ~/ 10) * 10;
      final ones = number % 10;
      final tensWord = _ordinalSpecial[tens];
      final onesWord = _ordinalSpecial[ones];
      if (tensWord != null && onesWord != null && ones > 0) {
        return '$tensWord $onesWord';
      }
    }

    if (number < 1000) {
      final hundreds = (number ~/ 100) * 100;
      final remainder = number % 100;
      if (hundreds == 100) {
        final rem = remainder == 0
            ? 'centésimo'
            : 'centésimo ${integerToOrdinal(remainder)}';
        return rem;
      }
      final hundredCardinal = _hundreds[hundreds];
      if (hundredCardinal != null) {
        // Approximate compound: "doscientos" → "ducentésimo" is rare;
        // fall back to cardinal + "avo" style for uncommon values.
        if (remainder == 0) {
          return '$hundredCardinalº';
        }
        return '$hundredCardinal ${integerToOrdinal(remainder)}';
      }
    }

    // Larger ordinals: use cardinal + "º" marker for clarity
    return '${integerToWords(number)}º';
  }

  String _convertGroups(List<int> groups, NumberingSystem system) {
    final words = <String>[];

    for (var i = groups.length - 1; i >= 0; i--) {
      final group = groups[i];
      if (group == 0) continue;

      if (system == NumberingSystem.indian) {
        final groupWords = _convertThreeDigits(group);
        if (i > 0 && i < _indianScales.length) {
          words.add('$groupWords ${_indianScales[i]}');
        } else {
          words.add(groupWords);
        }
        continue;
      }

      // International Spanish scales
      if (i == 0) {
        words.add(_convertThreeDigits(group));
        continue;
      }

      if (i == 1) {
        // Thousands: "mil" not "un mil"; "dos mil", …
        if (group == 1) {
          words.add('mil');
        } else {
          words.add('${_convertThreeDigits(group)} mil');
        }
        continue;
      }

      final singular = i < _internationalScalesSingular.length
          ? _internationalScalesSingular[i]
          : null;
      final plural = i < _internationalScalesPlural.length
          ? _internationalScalesPlural[i]
          : null;

      if (singular == null) {
        words.add(_convertThreeDigits(group));
        continue;
      }

      // "mil millones" / "mil billones" already include "mil"
      if (singular.startsWith('mil ')) {
        if (group == 1) {
          words.add(singular);
        } else {
          words.add('${_convertThreeDigits(group)} $singular');
        }
        continue;
      }

      if (group == 1) {
        words.add('un $singular');
      } else {
        final scale = plural ?? singular;
        words.add('${_convertThreeDigits(group)} $scale');
      }
    }

    return words.join(' ');
  }

  String _convertThreeDigits(int number) {
    if (number == 0) return '';
    if (number > 999) throw ArgumentError('Number must be less than 1000');

    if (number == 100) return 'cien';

    final words = <String>[];

    final hundreds = number ~/ 100;
    if (hundreds > 0) {
      words.add(_hundreds[hundreds * 100]!);
    }

    final remainder = number % 100;
    if (remainder > 0) {
      words.add(_convertTwoDigits(remainder));
    }

    return words.join(' ');
  }

  String _convertTwoDigits(int number) {
    if (number < 10) return _ones[number]!;
    if (number < 20) return _teens[number]!;
    if (number == 20) return _tens[20]!;
    if (number < 30) return _twenties[number]!;

    final tens = (number ~/ 10) * 10;
    final ones = number % 10;
    if (ones == 0) return _tens[tens]!;
    return '${_tens[tens]} $conjunctionWord ${_ones[ones]}';
  }

  /// Apocope: uno→un / veintiuno→veintiún before a following noun.
  String _apocopeForUnit(String words, String unit) {
    final feminine = _looksFeminine(unit);
    if (words.endsWith('veintiuno')) {
      final stem = words.substring(0, words.length - 'veintiuno'.length);
      return feminine ? '${stem}veintiuna' : '${stem}veintiún';
    }
    if (words == 'uno' || words.endsWith(' uno')) {
      final replacement = feminine ? 'una' : 'un';
      if (words == 'uno') return replacement;
      return '${words.substring(0, words.length - 3)}$replacement';
    }
    return words;
  }

  bool _looksFeminine(String unit) {
    final lower = unit.toLowerCase().trim();
    // Feminine nouns in our labels (libra, rupia, lira, piastra, …)
    return lower.contains('libra') ||
        lower.contains('rupia') ||
        lower.contains('lira') ||
        lower.endsWith('a');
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
          ? (decimalValue == 1 ? 'décimo' : 'décimos')
          : (decimalValue == 1 ? 'centésimo' : 'centésimos');
      return '$words $unit';
    }

    final limited = decimalPart.length > 3
        ? decimalPart.substring(0, 3)
        : decimalPart;
    final decimalValue = int.parse(limited);
    if (decimalValue == 0) return '';
    final words = integerToWords(decimalValue);
    final unit = decimalValue == 1 ? 'milésimo' : 'milésimos';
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
