import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  const lyd = CurrencyConfig.libyanDinar;

  group('Libyan dinar (LYD) config', () {
    test('code, 1000 dirhams, lookups', () {
      expect(lyd.code, 'LYD');
      expect(lyd.subUnitInMainUnit, 1000);
      expect(lyd.hasSubUnit, true);
      expect(CurrencyConfig.getByCode('lyd'), lyd);
      expect(CurrencyConfig.getAllCurrencies(), contains(lyd));
      expect(CurrencyConfig.getByCountry('Libya'), lyd);
      expect(CurrencyConfig.getByCountry('ليبيا'), lyd);
      expect(CurrencyConfig.getByCountry('لیبی'), lyd);
    });

    test('labels in every language', () {
      for (final language in Language.values) {
        expect(lyd.mainUnits[language], isNotNull, reason: '$language');
        expect(lyd.subUnits![language], isNotNull, reason: '$language');
      }
    });

    test('Arabic unit forms agree with the count', () {
      expect(lyd.getMainUnit(Language.ar, count: 1), 'دينار ليبي');
      expect(lyd.getMainUnit(Language.ar, count: 2), 'ديناران ليبيان');
      expect(lyd.getMainUnit(Language.ar, count: 7), 'دنانير ليبية');
      expect(lyd.getMainUnit(Language.ar, count: 25), 'ديناراً ليبياً');
      expect(lyd.getMainUnit(Language.ar, count: 300), 'دينار ليبي');
      expect(lyd.getSubUnit(Language.ar, count: 2), 'درهمان');
      expect(lyd.getSubUnit(Language.ar, count: 4), 'دراهم');
      expect(lyd.getSubUnit(Language.ar, count: 40), 'درهماً');
    });

    test('addLanguage(ar) replaces the Arabic forms', () {
      final custom = lyd.addLanguage(Language.ar, 'دينار', 'درهم');
      expect(custom.arabicMainForms, isNull);
      expect(custom.arabicSubForms, isNull);
      expect(custom.getMainUnit(Language.ar, count: 5), 'دينار');
      expect(lyd.addLanguage(Language.en, 'LD').arabicMainForms,
          lyd.arabicMainForms);
    });
  });

  group('Libyan dinar in Arabic', () {
    final ar = AmountToWords(Language.ar);
    String lydAr(num n) => ar.convert(n, currency: lyd);

    test('dinars: singular, dual, plural, accusative', () {
      expect(lydAr(0), 'صفر دينار ليبي');
      expect(lydAr(1), 'دينار ليبي واحد');
      expect(lydAr(2), 'ديناران ليبيان');
      expect(lydAr(3), 'ثلاثة دنانير ليبية');
      expect(lydAr(10), 'عشرة دنانير ليبية');
      expect(lydAr(11), 'أحد عشر ديناراً ليبياً');
      expect(lydAr(99), 'تسعة و تسعون ديناراً ليبياً');
      expect(lydAr(100), 'مائة دينار ليبي');
      expect(lydAr(101), 'مائة و واحد دينار ليبي');
      expect(lydAr(103), 'مائة و ثلاثة دنانير ليبية');
      expect(lydAr(111), 'مائة و أحد عشر ديناراً ليبياً');
      expect(lydAr(1000), 'ألف دينار ليبي');
      expect(lydAr(3000), 'ثلاثة آلاف دينار ليبي');
    });

    test('3-decimal dirhams', () {
      expect(lydAr(0.001), 'درهم واحد');
      expect(lydAr(0.002), 'درهمان');
      expect(lydAr(0.003), 'ثلاثة دراهم');
      expect(lydAr(0.005), 'خمسة دراهم');
      expect(lydAr(0.011), 'أحد عشر درهماً');
      expect(lydAr(0.5), 'خمسمائة درهم');
    });

    test('dinars and dirhams together', () {
      expect(lydAr(50.5), 'خمسون ديناراً ليبياً و خمسمائة درهم');
      expect(lydAr(50.500), 'خمسون ديناراً ليبياً و خمسمائة درهم');
      expect(lydAr(1.25), 'دينار ليبي واحد و مئتان و خمسون درهماً');
      expect(lydAr(1.005), 'دينار ليبي واحد و خمسة دراهم');
      expect(lydAr(2.002), 'ديناران ليبيان و درهمان');
      expect(
        lydAr(12.75),
        'اثنا عشر ديناراً ليبياً و سبعمائة و خمسون درهماً',
      );
    });

    test('large amounts', () {
      expect(lydAr(1000000), 'مليون دينار ليبي');
      expect(lydAr(1000000.000), 'مليون دينار ليبي');
      expect(
        lydAr(999.999),
        'تسعمائة و تسعة و تسعون ديناراً ليبياً و '
        'تسعمائة و تسعة و تسعون درهماً',
      );
    });

    test('string input and invoice wording', () {
      expect(
        '50.500'.toCurrency(language: Language.ar, currency: lyd),
        'خمسون ديناراً ليبياً و خمسمائة درهم',
      );
      expect(
        ar.convert(1250.5, currency: lyd, prefix: 'فقط ', suffix: ' لا غير'),
        'فقط ألف و مئتان و خمسون ديناراً ليبياً و خمسمائة درهم لا غير',
      );
    });
  });

  group('Libyan dinar in other languages', () {
    test('English', () {
      final en = AmountToWords(Language.en);
      expect(en.convert(1, currency: lyd), 'one libyan dinar');
      expect(
        en.convert(50.5, currency: lyd),
        'fifty libyan dinars and five hundred dirhams',
      );
      expect(en.convert(0.001, currency: lyd), 'one dirham');
    });

    test('Persian, Turkish, Spanish, Hindi', () {
      expect(
        AmountToWords(Language.fa).convert(2.002, currency: lyd),
        'دو دینار لیبی و دو درهم',
      );
      expect(
        AmountToWords(Language.tr).convert(2.002, currency: lyd),
        'iki libya dinarı ve iki dirhem',
      );
      expect(
        AmountToWords(Language.es).convert(1, currency: lyd),
        'un dinar libio',
      );
      expect(
        AmountToWords(Language.hi).convert(1, currency: lyd),
        'एक लीबियाई दिनार',
      );
    });
  });

  test('other Arabic currencies keep their uninflected labels', () {
    expect(
      AmountToWords(Language.ar)
          .convert(50.5, currency: CurrencyConfig.kuwaitiDinar),
      'خمسون دينار كويتي و خمسمائة فلس',
    );
  });
}
