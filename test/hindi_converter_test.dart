import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  group('Hindi converter', () {
    late AmountToWords converter;

    setUp(() {
      converter = AmountToWords(Language.hi);
    });

    test('zero and ones', () {
      expect(converter.toWords(0), 'शून्य');
      expect(converter.toWords(1), 'एक');
      expect(converter.toWords(5), 'पाँच');
      expect(converter.toWords(9), 'नौ');
    });

    test('teens and irregular under 100', () {
      expect(converter.toWords(10), 'दस');
      expect(converter.toWords(11), 'ग्यारह');
      expect(converter.toWords(21), 'इक्कीस');
      expect(converter.toWords(25), 'पच्चीस');
      expect(converter.toWords(99), 'निन्यानवे');
    });

    test('hundreds', () {
      expect(converter.toWords(100), 'एक सौ');
      expect(converter.toWords(101), 'एक सौ एक');
      expect(converter.toWords(200), 'दो सौ');
      expect(converter.toWords(123), 'एक सौ तेईस');
    });

    test('thousands and scales', () {
      expect(converter.toWords(1000), 'एक हज़ार');
      expect(converter.toWords(2000), 'दो हज़ार');
      expect(converter.toWords(1000000), 'एक मिलियन');
    });

    test('Indian numbering', () {
      expect(
        converter.toWords(100000, numberingSystem: NumberingSystem.indian),
        'एक लाख',
      );
      expect(
        converter.toWords(10000000, numberingSystem: NumberingSystem.indian),
        'एक करोड़',
      );
    });

    test('decimals', () {
      expect(converter.toWords(10.5), 'दस और पचास दशमांश');
      expect(converter.toWords(1.25), contains('शतांश'));
    });

    test('INR currency with plural', () {
      expect(
        converter.convert(1, currency: CurrencyConfig.indianRupee),
        'एक रुपया',
      );
      expect(
        converter.convert(2, currency: CurrencyConfig.indianRupee),
        'दो रुपये',
      );
      expect(
        converter.convert(1.50, currency: CurrencyConfig.indianRupee),
        'एक रुपया और पचास पैसे',
      );
    });

    test('USD in Hindi', () {
      expect(
        converter.convert(1, currency: CurrencyConfig.usDollar),
        'एक अमेरिकी डॉलर',
      );
      expect(
        converter.convert(10, currency: CurrencyConfig.usDollar),
        'दस अमेरिकी डॉलर',
      );
    });

    test('zero currency', () {
      expect(
        converter.convert(0, currency: CurrencyConfig.indianRupee),
        'शून्य रुपये',
      );
      expect(
        converter.convert(
          0,
          currency: CurrencyConfig.indianRupee,
          ignoreZeroCurrency: true,
        ),
        '',
      );
    });

    test('mixed format uses Devanagari digits', () {
      final mixed = converter.toMixed(2566);
      expect(mixed.contains('हज़ार'), true);
      expect(mixed.contains('२'), true);
      expect(mixed, '२ हज़ार और ५६६');
    });

    test('ordinals', () {
      expect(converter.toOrdinal(1), 'पहला');
      expect(converter.toOrdinal(2), 'दूसरा');
      expect(converter.toOrdinal(3), 'तीसरा');
      expect(converter.toOrdinal(10), 'दसवाँ');
      expect(converter.toOrdinal(21), 'इक्कीसवाँ');
    });

    test('negatives', () {
      expect(() => converter.toWords(-5), throwsArgumentError);
      expect(converter.toWords(-5, allowNegative: true), 'ऋण पाँच');
    });

    test('locale and Devanagari string parsing', () {
      expect(AmountToWords.fromLocale('hi').language, Language.hi);
      expect(Language.fromCode('hi'), Language.hi);
      expect('२१'.toWords(language: Language.hi), 'इक्कीस');
    });

    test('invoice only', () {
      expect(
        converter.convert(10, currency: CurrencyConfig.indianRupee, only: true),
        'दस रुपये मात्र',
      );
    });

    test('extensions', () {
      expect(21.toWords(language: Language.hi), 'इक्कीस');
      expect(1.toOrdinal(language: Language.hi), 'पहला');
    });
  });

  group('Hindi currency labels', () {
    test('rupee pluralization', () {
      expect(
        CurrencyConfig.indianRupee.getMainUnit(Language.hi, count: 1),
        'रुपया',
      );
      expect(
        CurrencyConfig.indianRupee.getMainUnit(Language.hi, count: 2),
        'रुपये',
      );
      expect(
        CurrencyConfig.indianRupee.getSubUnit(Language.hi, count: 1),
        'पैसा',
      );
      expect(
        CurrencyConfig.indianRupee.getSubUnit(Language.hi, count: 50),
        'पैसे',
      );
    });
  });
}
