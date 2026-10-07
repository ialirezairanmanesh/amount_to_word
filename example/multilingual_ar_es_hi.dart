import 'package:amount_to_word/amount_to_word.dart';

/// Arabic, Spanish, and Hindi samples (Phase 1 / 4).
void main() {
  final ar = AmountToWords(Language.ar);
  final es = AmountToWords(Language.es);
  final hi = AmountToWords(Language.hi);

  const amount = 1234.56;

  print('=== Cardinals ===');
  print('AR: ${ar.toWords(amount)}');
  print('ES: ${es.toWords(amount)}');
  print('HI: ${hi.toWords(amount)}');

  print('\n=== Currencies ===');
  print(
    'AR SAR: ${ar.convert(250.5, currency: CurrencyConfig.saudiRiyal)}',
  );
  print(
    'ES EUR: ${es.convert(89.99, currency: CurrencyConfig.euro)}',
  );
  print(
    'HI INR: ${hi.convert(1250.75, currency: CurrencyConfig.indianRupee)}',
  );

  print('\n=== Ordinals ===');
  print('AR 1st: ${ar.toOrdinal(1)}');
  print('ES 1st: ${es.toOrdinal(1)}');
  print('HI 1st: ${hi.toOrdinal(1)}');

  print('\n=== Mixed ===');
  print('ES: ${es.toMixed(2566)}');
  print('HI: ${hi.toMixed(2566)}');
}
