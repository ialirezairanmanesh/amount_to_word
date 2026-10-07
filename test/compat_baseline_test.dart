import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

/// Compatibility baseline for amount_to_word 2.0.x public API and outputs.
/// These expectations must stay green across additive 2.x releases.
void main() {
  group('2.0.x API surface', () {
    test('Language legacy values exist', () {
      expect(Language.fa.code, 'fa');
      expect(Language.en.code, 'en');
      expect(Language.tr.code, 'tr');
      expect(Language.fromCode('fa'), Language.fa);
    });

    test('AmountToWords constructors and methods', () {
      final c = AmountToWords(Language.en);
      expect(c.language, Language.en);
      expect(c.toWords(10), isNotEmpty);
      expect(c.convert(10, currency: CurrencyConfig.usDollar), isNotEmpty);
      expect(c.toMixed(2566), isNotEmpty);
      expect(
        c.convertToMixed(10, currency: CurrencyConfig.usDollar),
        isNotEmpty,
      );
      expect(c.integerToWords(10), isNotEmpty);
      expect(c.conjunctionWord, 'and');
      expect(c.isValidNumber(10), true);
      expect(AmountToWords.fromLocale('fa').language, Language.fa);
      expect(AmountToWords.createAll().containsKey(Language.en), true);
    });

    test('legacy CurrencyConfig factories', () {
      expect(CurrencyConfig.iranianRial.hasSubUnit, false);
      expect(CurrencyConfig.iranianToman.hasSubUnit, false);
      expect(CurrencyConfig.usDollar.hasSubUnit, true);
      expect(CurrencyConfig.euro.hasSubUnit, true);
      expect(CurrencyConfig.canadianDollar.hasSubUnit, true);
      expect(CurrencyConfig.turkishLira.hasSubUnit, true);
      expect(CurrencyConfig.afghanAfghani.hasSubUnit, false);
    });

    test('NumberFormatConfig presets', () {
      expect(NumberFormatConfig.words.format, NumberFormat.words);
      expect(NumberFormatConfig.mixed.format, NumberFormat.mixed);
      expect(
        NumberFormatConfig.languageDigits.format,
        NumberFormat.languageDigits,
      );
      expect(NumberFormatConfig.latinDigits.format, NumberFormat.latinDigits);
    });
  });

  group('2.0.x locked outputs FA/EN/TR', () {
    test('Persian cardinals', () {
      final c = AmountToWords(Language.fa);
      expect(c.toWords(0), 'صفر');
      expect(c.toWords(25), 'بیست و پنج');
      expect(c.toWords(1000), 'یک هزار');
      expect(c.toWords(10.5), 'ده و پنج دهم');
    });

    test('English cardinals', () {
      final c = AmountToWords(Language.en);
      expect(c.toWords(0), 'zero');
      expect(c.toWords(25), 'twenty-five');
      expect(c.toWords(1000), 'one thousand');
      expect(
        c.convert(123.45, currency: CurrencyConfig.usDollar),
        'one hundred twenty-three dollars and forty-five cents',
      );
    });

    test('Turkish cardinals', () {
      final c = AmountToWords(Language.tr);
      expect(c.toWords(0), 'sıfır');
      expect(c.toWords(100), 'yüz');
      expect(c.toWords(1000), 'bin');
    });

    test('negatives still throw', () {
      expect(
        () => AmountToWords(Language.en).toWords(-1),
        throwsArgumentError,
      );
    });
  });
}
