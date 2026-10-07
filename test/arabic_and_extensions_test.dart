import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  group('Arabic converter', () {
    late AmountToWords converter;

    setUp(() {
      converter = AmountToWords(Language.ar);
    });

    test('basic numbers', () {
      expect(converter.toWords(0), 'صفر');
      expect(converter.toWords(1), 'واحد');
      expect(converter.toWords(2), 'اثنان');
      expect(converter.toWords(10), 'عشرة');
      expect(converter.toWords(11), 'أحد عشر');
      expect(converter.toWords(21), 'واحد و عشرون');
      expect(converter.toWords(100), 'مائة');
      expect(converter.toWords(200), 'مئتان');
    });

    test('thousands and large', () {
      expect(converter.toWords(1000), 'ألف');
      expect(converter.toWords(2000), 'ألفان');
      expect(converter.toWords(3000), 'ثلاثة آلاف');
      expect(converter.toWords(1000000), 'مليون');
      expect(converter.toWords(123), 'مائة و ثلاثة و عشرون');
    });

    test('currency SAR', () {
      expect(
        converter.convert(250.50, currency: CurrencyConfig.saudiRiyal),
        'مئتان و خمسون ريال سعودي و خمسون هللة',
      );
    });

    test('currency USD in Arabic', () {
      expect(
        converter.convert(1, currency: CurrencyConfig.usDollar),
        'واحد دولار أمريكي',
      );
    });

    test('mixed format uses Arabic-Indic digits', () {
      final mixed = converter.toMixed(2566);
      expect(mixed.contains('ألف'), true);
      expect(mixed.contains('٢'), true);
    });

    test('locale detection', () {
      expect(AmountToWords.fromLocale('ar').language, Language.ar);
      expect(Language.fromCode('ar'), Language.ar);
    });

    test('negatives throw', () {
      expect(() => converter.toWords(-5), throwsArgumentError);
    });
  });

  group('MENA currencies', () {
    test('predefined configs', () {
      expect(CurrencyConfig.saudiRiyal.hasSubUnit, true);
      expect(CurrencyConfig.uaeDirham.hasSubUnit, true);
      expect(CurrencyConfig.qatariRiyal.hasSubUnit, true);
      expect(CurrencyConfig.kuwaitiDinar.subUnitInMainUnit, 1000);
      expect(CurrencyConfig.iraqiDinar.subUnitInMainUnit, 1000);
      expect(CurrencyConfig.egyptianPound.hasSubUnit, true);
    });

    test('English labels for MENA', () {
      final en = AmountToWords(Language.en);
      expect(
        en.convert(10, currency: CurrencyConfig.saudiRiyal),
        'ten saudi riyals',
      );
      expect(
        en.convert(5, currency: CurrencyConfig.uaeDirham),
        'five uae dirhams',
      );
      expect(
        en.convert(1, currency: CurrencyConfig.egyptianPound),
        'one egyptian pound',
      );
    });

    test('getAllCurrencies includes MENA', () {
      final all = CurrencyConfig.getAllCurrencies();
      expect(all.length, greaterThanOrEqualTo(13));
      expect(all.contains(CurrencyConfig.saudiRiyal), true);
      expect(all.contains(CurrencyConfig.iranianToman), true);
    });
  });

  group('Extensions', () {
    test('num.toWords', () {
      expect(123.toWords(), 'one hundred twenty-three');
      expect(25.toWords(language: Language.fa), 'بیست و پنج');
      expect(21.toWords(language: Language.ar), 'واحد و عشرون');
    });

    test('num.toCurrency', () {
      expect(
        1.5.toCurrency(currency: CurrencyConfig.usDollar),
        'one dollar and fifty cents',
      );
      expect(
        100.toCurrency(
          language: Language.fa,
          currency: CurrencyConfig.iranianToman,
        ),
        'صد تومان',
      );
    });

    test('num.toMixed', () {
      expect(2566.toMixed().contains('thousand'), true);
    });

    test('String.toWords with Latin and Persian digits', () {
      expect('123'.toWords(), 'one hundred twenty-three');
      expect('۲۵'.toWords(language: Language.fa), 'بیست و پنج');
      expect('١٢'.toWords(language: Language.ar), 'اثنا عشر');
    });

    test('String invalid throws', () {
      expect(() => 'abc'.toWords(), throwsFormatException);
    });
  });
}
