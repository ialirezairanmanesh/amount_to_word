import 'package:amount_to_word/amount_to_word.dart';

/// BigInt APIs and Indian numbering (Phase 2+).
void main() {
  final en = AmountToWords(Language.en);
  final hi = AmountToWords(Language.hi);

  print('=== BigInt ===');
  final huge = BigInt.parse('12345678901234567890');
  print(en.toWordsBigInt(huge));
  print(huge.toWords(language: Language.en));

  print('\n=== Indian numbering (EN) ===');
  print(
    en.toWords(
      1500000,
      numberingSystem: NumberingSystem.indian,
    ),
  ); // fifteen lakh

  print(
    en.toMixed(
      1500000,
      formatConfig: NumberFormatConfig.indianMixed,
    ),
  );

  print('\n=== Indian numbering (Hindi) ===');
  print(
    hi.toWords(
      1500000,
      numberingSystem: NumberingSystem.indian,
    ),
  ); // पंद्रह लाख

  print('\n=== INR with Indian scale ===');
  print(
    hi.convert(
      125000.50,
      currency: CurrencyConfig.indianRupee,
      numberingSystem: NumberingSystem.indian,
    ),
  );
}
