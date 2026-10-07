import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  group('Spanish converter', () {
    late AmountToWords converter;

    setUp(() {
      converter = AmountToWords(Language.es);
    });

    test('zero and ones', () {
      expect(converter.toWords(0), 'cero');
      expect(converter.toWords(1), 'uno');
      expect(converter.toWords(2), 'dos');
      expect(converter.toWords(9), 'nueve');
    });

    test('teens and twenties', () {
      expect(converter.toWords(10), 'diez');
      expect(converter.toWords(11), 'once');
      expect(converter.toWords(15), 'quince');
      expect(converter.toWords(16), 'dieciséis');
      expect(converter.toWords(20), 'veinte');
      expect(converter.toWords(21), 'veintiuno');
      expect(converter.toWords(22), 'veintidós');
      expect(converter.toWords(29), 'veintinueve');
    });

    test('tens with y', () {
      expect(converter.toWords(30), 'treinta');
      expect(converter.toWords(31), 'treinta y uno');
      expect(converter.toWords(45), 'cuarenta y cinco');
      expect(converter.toWords(99), 'noventa y nueve');
    });

    test('hundreds', () {
      expect(converter.toWords(100), 'cien');
      expect(converter.toWords(101), 'ciento uno');
      expect(converter.toWords(200), 'doscientos');
      expect(converter.toWords(500), 'quinientos');
      expect(converter.toWords(123), 'ciento veintitrés');
    });

    test('thousands and millions', () {
      expect(converter.toWords(1000), 'mil');
      expect(converter.toWords(2000), 'dos mil');
      expect(converter.toWords(1000000), 'un millón');
      expect(converter.toWords(2000000), 'dos millones');
      expect(converter.toWords(1000000000), 'mil millones');
    });

    test('decimals', () {
      expect(converter.toWords(10.5), 'diez y cincuenta décimos');
      expect(converter.toWords(1.25), contains('centésimos'));
    });

    test('currency USD with apocope and con', () {
      expect(
        converter.convert(1, currency: CurrencyConfig.usDollar),
        'un dólar',
      );
      expect(
        converter.convert(2, currency: CurrencyConfig.usDollar),
        'dos dólares',
      );
      expect(
        converter.convert(21, currency: CurrencyConfig.usDollar),
        'veintiún dólares',
      );
      expect(
        converter.convert(1.50, currency: CurrencyConfig.usDollar),
        'un dólar con cincuenta centavos',
      );
    });

    test('currency EUR', () {
      expect(converter.convert(1, currency: CurrencyConfig.euro), 'un euro');
      expect(
        converter.convert(5, currency: CurrencyConfig.euro),
        'cinco euros',
      );
    });

    test('feminine currency apocope', () {
      expect(
        converter.convert(1, currency: CurrencyConfig.britishPound),
        'una libra esterlina',
      );
      expect(
        converter.convert(21, currency: CurrencyConfig.britishPound),
        'veintiuna libras esterlinas',
      );
    });

    test('zero currency', () {
      expect(
        converter.convert(0, currency: CurrencyConfig.usDollar),
        'cero dólares',
      );
      expect(
        converter.convert(
          0,
          currency: CurrencyConfig.usDollar,
          ignoreZeroCurrency: true,
        ),
        '',
      );
    });

    test('mixed format uses Latin digits and scales', () {
      final mixed = converter.toMixed(2566);
      expect(mixed.contains('mil'), true);
      expect(mixed.contains('2'), true);
      expect(mixed, '2 mil 566');
    });

    test('ordinals', () {
      expect(converter.toOrdinal(1), 'primero');
      expect(converter.toOrdinal(2), 'segundo');
      expect(converter.toOrdinal(3), 'tercero');
      expect(converter.toOrdinal(11), 'undécimo');
      expect(converter.toOrdinal(21), 'vigésimo primero');
    });

    test('negatives', () {
      expect(() => converter.toWords(-5), throwsArgumentError);
      expect(converter.toWords(-5, allowNegative: true), 'menos cinco');
    });

    test('locale detection', () {
      expect(AmountToWords.fromLocale('es').language, Language.es);
      expect(Language.fromCode('es'), Language.es);
    });

    test('invoice only', () {
      expect(
        converter.convert(10, currency: CurrencyConfig.usDollar, only: true),
        'diez dólares solo',
      );
    });

    test('extension', () {
      expect(21.toWords(language: Language.es), 'veintiuno');
      expect(1.toOrdinal(language: Language.es), 'primero');
    });
  });

  group('Spanish currency labels', () {
    test('predefined units exist', () {
      expect(
        CurrencyConfig.usDollar.getMainUnit(Language.es, count: 1),
        'dólar',
      );
      expect(
        CurrencyConfig.usDollar.getMainUnit(Language.es, count: 2),
        'dólares',
      );
      expect(CurrencyConfig.euro.getMainUnit(Language.es, count: 1), 'euro');
      expect(CurrencyConfig.saudiRiyal.getMainUnit(Language.es), 'riyal saudí');
    });
  });
}
