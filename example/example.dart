import 'package:amount_to_word/amount_to_word.dart';

/// Minimal example for converting numbers and amounts to words.
void main() {
  final en = AmountToWords(Language.en);
  final fa = AmountToWords(Language.fa);
  final tr = AmountToWords(Language.tr);

  // Numbers to words
  print(en.toWords(12345)); // twelve thousand three hundred forty-five
  print(fa.toWords(12345)); // دوازده هزار و سیصد و چهل و پنج
  print(tr.toWords(12345)); // on iki bin üç yüz kırk beş

  // Amounts with currency
  print(en.convert(123.45, currency: CurrencyConfig.usDollar));
  // one hundred twenty-three dollars and forty-five cents

  print(fa.convert(1000, currency: CurrencyConfig.iranianToman));
  // یک هزار تومان

  // Mixed format (digits + scale words)
  print(en.toMixed(1500000)); // 1 million 500 thousand
}
