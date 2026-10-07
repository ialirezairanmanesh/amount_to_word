import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  group('Richer numeric string parsing', () {
    test('spaces, underscores, plus sign', () {
      expect('1 234'.toWords(), 'one thousand two hundred thirty-four');
      expect('1_234'.toWords(), 'one thousand two hundred thirty-four');
      expect('+25'.toWords(language: Language.fa), 'بیست و پنج');
    });

    test('European decimal format', () {
      expect('1.234,5'.toWords(), contains('thousand'));
      expect(
        NumericStringParser.parse('1.234,56').decimalDigits,
        '56',
      );
      expect(NumericStringParser.parse('1.234,56').integerDigits, '1234');
    });

    test('US commas still work', () {
      expect('1,234.5'.toWords(), contains('thousand'));
    });

    test('Persian and Arabic-Indic digits', () {
      expect('۱٬۲۳۴'.toWords(language: Language.fa), contains('هزار'));
      expect('١٢٣'.toWords(language: Language.ar), contains('مائة'));
    });

    test('invalid still throws', () {
      expect(() => 'abc'.toWords(), throwsFormatException);
      expect(() => ''.toWords(), throwsFormatException);
    });
  });

  group('Ordinals', () {
    test('English', () {
      final en = AmountToWords(Language.en);
      expect(en.toOrdinal(1), 'first');
      expect(en.toOrdinal(2), 'second');
      expect(en.toOrdinal(3), 'third');
      expect(en.toOrdinal(21), 'twenty-first');
      expect(en.toOrdinal(12), 'twelfth');
      expect(1.toOrdinal(), 'first');
    });

    test('Persian', () {
      final fa = AmountToWords(Language.fa);
      expect(fa.toOrdinal(1), 'اول');
      expect(fa.toOrdinal(2), 'دوم');
      expect(fa.toOrdinal(3), 'سوم');
      expect(fa.toOrdinal(4), 'چهارم');
      expect(fa.toOrdinal(21), 'بیست و یکم');
    });

    test('Turkish', () {
      final tr = AmountToWords(Language.tr);
      expect(tr.toOrdinal(1), 'birinci');
      expect(tr.toOrdinal(2), 'ikinci');
      expect(tr.toOrdinal(5), 'beşinci');
    });

    test('Arabic', () {
      final ar = AmountToWords(Language.ar);
      expect(ar.toOrdinal(1), 'الأول');
      expect(ar.toOrdinal(2), 'الثاني');
      expect(ar.toOrdinal(10), 'العاشر');
    });
  });

  group('Invoice options', () {
    test('prefix and suffix', () {
      final en = AmountToWords(Language.en);
      expect(
        en.convert(
          10,
          currency: CurrencyConfig.usDollar,
          prefix: 'Amount: ',
          suffix: '.',
        ),
        'Amount: ten dollars.',
      );
    });

    test('only suffix', () {
      final en = AmountToWords(Language.en);
      expect(
        en.convert(5, currency: CurrencyConfig.usDollar, only: true),
        'five dollars only',
      );
      expect(
        AmountToWords(Language.fa).convert(
          5,
          currency: CurrencyConfig.iranianToman,
          only: true,
        ),
        'پنج تومان فقط',
      );
    });

    test('ignoreZeroCurrency', () {
      final en = AmountToWords(Language.en);
      expect(
        en.convert(0, currency: CurrencyConfig.usDollar),
        'zero dollars',
      );
      expect(
        en.convert(
          0,
          currency: CurrencyConfig.usDollar,
          ignoreZeroCurrency: true,
        ),
        '',
      );
      // Fractional still omits zero main unit (existing behavior)
      expect(
        en.convert(0.5, currency: CurrencyConfig.usDollar),
        'fifty cents',
      );
    });
  });

  group('Negatives (additive allowNegative)', () {
    test('default still throws', () {
      expect(
        () => AmountToWords(Language.en).toWords(-1),
        throwsArgumentError,
      );
      expect(() => (-1).toWords(), throwsArgumentError);
    });

    test('allowNegative converts to words', () {
      expect(
        AmountToWords(Language.en).toWords(-5, allowNegative: true),
        'minus five',
      );
      expect(
        AmountToWords(Language.fa).toWords(-5, allowNegative: true),
        'منفی پنج',
      );
      expect(
        AmountToWords(Language.tr).toWords(-5, allowNegative: true),
        'eksi beş',
      );
      expect(
        AmountToWords(Language.ar).toWords(-5, allowNegative: true),
        'سالب خمسة',
      );
      expect((-12).toWords(allowNegative: true), 'minus twelve');
      expect(
        '-25'.toWords(language: Language.fa, allowNegative: true),
        'منفی بیست و پنج',
      );
    });

    test('BigInt allowNegative', () {
      expect(
        AmountToWords(Language.en).toWordsBigInt(
          BigInt.from(-3),
          allowNegative: true,
        ),
        'minus three',
      );
    });
  });

  group('Decimal precision', () {
    test('KWD uses 3 decimal places for fils', () {
      final en = AmountToWords(Language.en);
      // 1.5 → 1.500 → 500 fils (not 50 from legacy 2-digit pad)
      expect(
        en.convert(1.5, currency: CurrencyConfig.kuwaitiDinar),
        'one kuwaiti dinar and five hundred filses',
      );
    });

    test('opt-in decimalPlaces for cardinals', () {
      final fa = AmountToWords(Language.fa);
      expect(
        fa.toWords(1.234, decimalPlaces: 3),
        'یک و دویست و سی و چهار هزارم',
      );
    });

    test('string path preserves decimal digits', () {
      expect(
        '1.5'.toCurrency(currency: CurrencyConfig.usDollar),
        'one dollar and fifty cents',
      );
    });

    test('float noise does not explode digits', () {
      // 0.1 + 0.2 is famously noisy in IEEE doubles
      final noisy = 0.1 + 0.2;
      final en = AmountToWords(Language.en);
      final words = en.toWords(noisy);
      // Should normalize to ~0.3, not a huge digit dump or scientific form
      expect(words.toLowerCase().contains('e+'), false);
      expect(words.toLowerCase().contains('e-'), false);
      expect(words.split(RegExp(r'\s+')).length, lessThan(8));
    });
  });
}
