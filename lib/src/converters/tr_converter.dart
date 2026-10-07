import 'package:amount_to_word/amount_to_word.dart';

/// Turkish number to words converter
class TrConverter extends ConverterBase {
  @override
  Language get language => Language.tr;

  @override
  String get conjunctionWord => 've';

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
    '', // units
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

    // Main unit - Turkish
    final mainUnit = currency.getMainUnit(Language.tr, count: integerPart);
    if (integerPart > 0) {
      result =
          '${integerToWords(integerPart, numberingSystem: numberingSystem)} $mainUnit';
    }

    // Sub unit - only if currency has subUnit
    if (decimalPart != null && decimalPart.isNotEmpty) {
      final decimalValue = int.parse(decimalPart.padRight(2, '0'));
      if (decimalValue > 0) {
        final subUnit = currency.getSubUnit(Language.tr, count: decimalValue);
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
        ? 'sıfır ${currency.getMainUnit(Language.tr, count: 0)}'
        : result;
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

      final groupWords = _convertThreeDigits(group);

      if (i > 0 && i < scales.length) {
        // Türkçe'de "bir bin" değil "bin" deriz (international thousand only)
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

    // Yüzler
    final hundreds = number ~/ 100;
    if (hundreds > 0) {
      if (hundreds == 1) {
        words.add('yüz'); // "bir yüz" değil "yüz"
      } else {
        words.add(_hundreds[hundreds * 100]!);
      }
    }

    // Kalan (onlar ve birler)
    final remainder = number % 100;

    if (remainder >= 10 && remainder <= 19) {
      // 10-19 arası sayılar
      words.add(_teens[remainder]!);
    } else {
      // Onlar
      final tens = remainder ~/ 10;
      if (tens > 0) {
        words.add(_tens[tens * 10]!);
      }

      // Birler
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

    // Ondalık kısmı tamsayıya çevir
    final paddedDecimal = decimalPart.padRight(2, '0').substring(0, 2);
    final decimalValue = int.parse(paddedDecimal);

    if (decimalValue == 0) return '';

    final words = integerToWords(decimalValue);

    // Ondalık birimini belirle
    String unit;
    switch (decimalPart.length) {
      case 1:
        unit = decimalValue == 1 ? 'onda' : 'onda';
        break;
      case 2:
        unit = decimalValue == 1 ? 'yüzde' : 'yüzde';
        break;
      default:
        unit = 'yüzde';
    }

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
