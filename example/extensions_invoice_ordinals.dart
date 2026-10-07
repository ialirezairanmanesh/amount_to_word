import 'package:amount_to_word/amount_to_word.dart';

/// Extensions, ordinals, invoice options, and opt-in negatives (Phase 3+).
void main() {
  print('=== Extensions ===');
  print(123.toWords()); // one hundred twenty-three (EN default)
  print(123.toWords(language: Language.fa));
  print('1234.56'.toWords(language: Language.fa));

  print('\n=== Ordinals ===');
  print(1.toOrdinal()); // first
  print(1.toOrdinal(language: Language.fa)); // اول
  print(1.toOrdinal(language: Language.es)); // primero

  print('\n=== Invoice options ===');
  print(
    100.50.toCurrency(
      currency: CurrencyConfig.usDollar,
      only: true,
      prefix: 'Amount: ',
    ),
  );
  // Amount: one hundred dollars and fifty cents only

  print(
    0.toCurrency(
      currency: CurrencyConfig.usDollar,
      ignoreZeroCurrency: true,
    ),
  ); // (empty)

  print('\n=== Negatives (opt-in) ===');
  print((-42).toWords(allowNegative: true)); // minus forty-two
  print((-42).toWords(language: Language.fa, allowNegative: true)); // منفی …
}
