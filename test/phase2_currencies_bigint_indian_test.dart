import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  group('Phase 2 currencies', () {
    test('predefined configs and codes', () {
      expect(CurrencyConfig.britishPound.code, 'GBP');
      expect(CurrencyConfig.australianDollar.code, 'AUD');
      expect(CurrencyConfig.newZealandDollar.code, 'NZD');
      expect(CurrencyConfig.swissFranc.code, 'CHF');
      expect(CurrencyConfig.japaneseYen.code, 'JPY');
      expect(CurrencyConfig.japaneseYen.hasSubUnit, false);
      expect(CurrencyConfig.chineseYuan.code, 'CNY');
      expect(CurrencyConfig.indianRupee.code, 'INR');
      expect(CurrencyConfig.southKoreanWon.code, 'KRW');
      expect(CurrencyConfig.southKoreanWon.hasSubUnit, false);
      expect(CurrencyConfig.pakistaniRupee.code, 'PKR');
      expect(CurrencyConfig.bangladeshiTaka.code, 'BDT');
    });

    test('existing currencies expose ISO codes', () {
      expect(CurrencyConfig.usDollar.code, 'USD');
      expect(CurrencyConfig.euro.code, 'EUR');
      expect(CurrencyConfig.saudiRiyal.code, 'SAR');
    });

    test('getByCode', () {
      expect(CurrencyConfig.getByCode('gbp'), CurrencyConfig.britishPound);
      expect(CurrencyConfig.getByCode('INR'), CurrencyConfig.indianRupee);
      expect(CurrencyConfig.getByCode('xyz'), isNull);
    });

    test('English conversion samples', () {
      final en = AmountToWords(Language.en);
      expect(
        en.convert(10.50, currency: CurrencyConfig.britishPound),
        'ten pounds and fifty pennies',
      );
      expect(
        en.convert(1, currency: CurrencyConfig.japaneseYen),
        'one yen',
      );
      expect(
        en.convert(5, currency: CurrencyConfig.indianRupee),
        'five indian rupees',
      );
      expect(
        en.convert(100, currency: CurrencyConfig.bangladeshiTaka),
        'one hundred takas',
      );
    });

    test('getAllCurrencies includes Phase 2', () {
      final all = CurrencyConfig.getAllCurrencies();
      expect(all.length, 24);
      expect(all.contains(CurrencyConfig.britishPound), true);
      expect(all.contains(CurrencyConfig.indianRupee), true);
    });

    test('getByCountry for Phase 2', () {
      expect(CurrencyConfig.getByCountry('Japan'), CurrencyConfig.japaneseYen);
      expect(CurrencyConfig.getByCountry('India'), CurrencyConfig.indianRupee);
      expect(
        CurrencyConfig.getByCountry('Australia'),
        CurrencyConfig.australianDollar,
      );
    });
  });

  group('Indian numbering', () {
    test('English lakh and crore', () {
      final en = AmountToWords(Language.en);
      expect(
        en.toWords(100000, numberingSystem: NumberingSystem.indian),
        'one lakh',
      );
      expect(
        en.toWords(10000000, numberingSystem: NumberingSystem.indian),
        'one crore',
      );
      expect(
        en.toWords(1234567, numberingSystem: NumberingSystem.indian),
        'twelve lakh thirty-four thousand five hundred sixty-seven',
      );
    });

    test('international remains default', () {
      final en = AmountToWords(Language.en);
      expect(en.toWords(100000), 'one hundred thousand');
      expect(en.toWords(1000000), 'one million');
    });

    test('via NumberFormatConfig mixed', () {
      final en = AmountToWords(Language.en);
      final mixed = en.toMixed(
        125000,
        formatConfig: NumberFormatConfig.indianMixed,
      );
      expect(mixed.contains('lakh'), true);
    });

    test('Indian commas', () {
      expect(
        NumberFormatter.addCommasToNumber(
          '12345678',
          numberingSystem: NumberingSystem.indian,
        ),
        '1,23,45,678',
      );
      expect(
        NumberFormatter.addCommasToNumber('12345678'),
        '12,345,678',
      );
    });

    test('extension opt-in', () {
      expect(
        100000.toWords(numberingSystem: NumberingSystem.indian),
        'one lakh',
      );
    });
  });

  group('BigInt APIs', () {
    test('toWordsBigInt matches int path for small values', () {
      final en = AmountToWords(Language.en);
      expect(en.toWordsBigInt(BigInt.from(123)), en.toWords(123));
      expect(
        en.toWordsBigInt(
          BigInt.from(100000),
          numberingSystem: NumberingSystem.indian,
        ),
        'one lakh',
      );
    });

    test('large BigInt beyond num precision', () {
      final en = AmountToWords(Language.en);
      final huge = BigInt.parse('1000000000000000000'); // 10^18
      final words = en.toWordsBigInt(huge);
      expect(words.contains('quintillion'), true);
      expect(en.isValidBigInt(huge), true);
    });

    test('BigInt extension', () {
      expect(BigInt.from(42).toWords(), 'forty-two');
      expect(
        BigInt.from(100000).toWords(numberingSystem: NumberingSystem.indian),
        'one lakh',
      );
    });

    test('String.toWordsBigInt', () {
      expect(
        '1000000000000000000'.toWordsBigInt(),
        contains('quintillion'),
      );
    });

    test('negatives throw', () {
      final en = AmountToWords(Language.en);
      expect(
        () => en.toWordsBigInt(BigInt.from(-1)),
        throwsArgumentError,
      );
    });
  });
}
