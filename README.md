# Amount to Word — Number & Currency to Words for Flutter & Dart

**Convert numbers and money amounts to words** in **Persian (Farsi), English, Turkish, Arabic, Spanish, and Hindi** — with **24 currencies**, ordinals, invoice helpers, Indian numbering (lakh/crore), BigInt, and Flutter locale detection.

Ideal for **invoices, receipts, banking, e-commerce, and multilingual financial apps**.

[![Pub Version](https://img.shields.io/pub/v/amount_to_word.svg?label=pub.dev&color=0175C2)](https://pub.dev/packages/amount_to_word)
[![Pub Likes](https://img.shields.io/pub/likes/amount_to_word.svg?label=likes)](https://pub.dev/packages/amount_to_word/score)
[![Pub Points](https://img.shields.io/pub/points/amount_to_word.svg?label=points)](https://pub.dev/packages/amount_to_word/score)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/ialirezairanmanesh/amount_to_word?style=social)](https://github.com/ialirezairanmanesh/amount_to_word)

> **⭐ If this package saves you time, please [star the repo on GitHub](https://github.com/ialirezairanmanesh/amount_to_word)** — it helps others discover it and keeps development going. Thank you!

```dart
12345.toWords(language: Language.fa);  // دوازده هزار و سیصد و چهل و پنج
12.5.toCurrency(currency: CurrencyConfig.usDollar);
// twelve dollars and fifty cents
```

---

## Why `amount_to_word`?

| | |
|---|---|
| **6 languages** | Persian, English, Turkish, Arabic, Spanish, Hindi — native grammar & pluralization |
| **24 currencies** | IRR/IRT, USD, EUR, GBP, MENA, Asia-Pacific + custom currencies |
| **Invoice-ready** | `prefix` / `suffix` / `only` / `ignoreZeroCurrency` |
| **Extensions** | `123.toWords()`, `1.toOrdinal()`, `BigInt.toWords()`, numeric strings |
| **Indian numbering** | Opt-in lakh / crore scales |
| **BigInt** | Amounts beyond safe `num` precision |
| **Flutter locale** | `AmountToWords.fromContext(context)` |
| **Light footprint** | No `intl` — Flutter only for optional locale hooks |
| **Stable API** | `^2.0.x`–`^2.5.x` callers stay compatible |

**Search keywords:** number to words · amount to words · currency to words · Persian number to words · Flutter invoice text · Dart localization · تبدیل عدد به حروف

---

## Table of contents

- [Installation](#installation)
- [Quick start](#quick-start)
- [Languages](#supported-languages)
- [Currencies](#supported-currencies)
- [Number formats](#number-formats)
- [Features in depth](#features-in-depth)
- [Flutter integration](#flutter-integration)
- [API overview](#api-overview)
- [Examples](#examples)
- [Performance](#performance)
- [Contributing](#contributing)
- [Support & star](#support--star)
- [License](#license)

---

## Installation

Add to `pubspec.yaml`:

```yaml
dependencies:
  amount_to_word: ^2.5.1
```

```bash
flutter pub get
# or: dart pub get
```

Requires **Dart ^3.5.0**. Core conversion works in any Dart/Flutter app; `AmountToWords.fromContext` needs a Flutter `BuildContext`.

---

## Quick start

```dart
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  final fa = AmountToWords(Language.fa);
  final en = AmountToWords(Language.en);

  print(fa.toWords(12345));
  // دوازده هزار و سیصد و چهل و پنج

  print(en.convert(1250.75, currency: CurrencyConfig.usDollar));
  // one thousand two hundred fifty dollars and seventy-five cents

  print(fa.convert(1_000_000, currency: CurrencyConfig.iranianToman));
  // یک میلیون تومان
}
```

### Extensions (one-liners)

```dart
print(123.toWords());                                    // one hundred twenty-three
print(25.toWords(language: Language.fa));                // بیست و پنج
print(21.toWords(language: Language.ar));                // واحد و عشرون
print(21.toWords(language: Language.es));                // veintiuno
print(21.toWords(language: Language.hi));                // इक्कीस

print(12.5.toCurrency(currency: CurrencyConfig.usDollar));
print(1.5.toCurrency(language: Language.hi, currency: CurrencyConfig.indianRupee));

print('۲۵'.toWords(language: Language.fa));
print('١٢'.toWords(language: Language.ar));
```

### Indian numbering & BigInt

```dart
print(100000.toWords(numberingSystem: NumberingSystem.indian)); // one lakh

print(BigInt.parse('1000000000000000000').toWords()); // one quintillion
print(CurrencyConfig.getByCode('GBP')!.getMainUnit(Language.en)); // pound
```

### Ordinals, negatives & invoices

```dart
print(1.toOrdinal());                                    // first
print(21.toOrdinal(language: Language.fa));              // بیست و یکم

print((-5).toWords(allowNegative: true));                // minus five

print(AmountToWords(Language.en).convert(
  100,
  currency: CurrencyConfig.usDollar,
  prefix: 'Amount: ',
  only: true,
));
// Amount: one hundred dollars only
```

---

## Supported languages

| Language | Code | Cardinals | Currency | Ordinals | Mixed |
|----------|------|----------|----------|----------|-------|
| Persian (Farsi) | `fa` | ✅ | ✅ | ✅ | ✅ |
| English | `en` | ✅ | ✅ | ✅ | ✅ |
| Turkish | `tr` | ✅ | ✅ | ✅ | ✅ |
| Arabic | `ar` | ✅ | ✅ | ✅ | ✅ |
| Spanish | `es` | ✅ | ✅ | ✅ | ✅ |
| Hindi | `hi` | ✅ | ✅ | ✅ | ✅ |

---

## Supported currencies

| Currency | Decimals | Notes |
|----------|----------|--------|
| Iranian Rial / Toman | ❌ | Local usage (no subunits) |
| USD, EUR, CAD, GBP, AUD, NZD, CHF | ✅ | Full pluralization |
| Turkish Lira, Afghan Afghani | ✅ / ❌ | Regional |
| SAR, AED, QAR, KWD, IQD, LYD, EGP | ✅ | MENA (KWD/IQD: 1000 fils; LYD: 1000 dirhams, Arabic dual/plural) |
| JPY, CNY, INR, KRW, PKR, BDT | ✅ / ❌ | Asia-Pacific |

ISO-style lookup: `CurrencyConfig.getByCode('INR')`. Define **custom currencies** with `CurrencyConfig(...)`.

---

## Number formats

| Format | Persian | English |
|--------|---------|---------|
| **Words** | دو هزار و پانصد و شصت و شش | two thousand five hundred sixty-six |
| **Mixed** | ۲ هزار و ۵۶۶ | 2 thousand 566 |
| **Language digits** | ۲,۵۶۶ | 2,566 |
| **Latin digits** | 2,566 | 2,566 |

```dart
final converter = AmountToWords(Language.fa);
print(converter.toMixed(2566)); // ۲ هزار و ۵۶۶
print(converter.convertToMixed(2566.75, currency: CurrencyConfig.usDollar));
```

Configure thresholds and commas with `NumberFormatConfig`.

---

## Features in depth

### Custom currency

```dart
final bitcoin = CurrencyConfig(
  mainUnits: {
    Language.en: 'bitcoin',
    Language.fa: 'بیت‌کوین',
  },
  subUnits: {
    Language.en: 'satoshi',
    Language.fa: 'ساتوشی',
  },
  subUnitInMainUnit: 100000000,
);

print(AmountToWords(Language.en).convert(1.5, currency: bitcoin));
```

### Pluralization (examples)

- **English:** dollar → dollars, penny → pennies  
- **Spanish:** dólar canadiense → dólares canadienses; apocope `un` / `veintiún`  
- **Hindi:** रुपया → रुपये, पैसा → पैसे  
- **Arabic (LYD):** دينار ليبي واحد، ديناران ليبيان، ثلاثة دنانير ليبية، أحد عشر ديناراً ليبياً — via `ArabicUnitForms`  
- **Persian & Turkish:** currency units typically uninflected  

### Range & negatives

- Default range: `0` … `999,999,999,999,999` (larger via BigInt APIs)  
- Negatives throw unless `allowNegative: true`  
- Currency decimals follow `subUnitInMainUnit` (e.g. KWD: 3 digits)

### Packaging

- **Pure Dart:** converters, currencies, extensions, ordinals, BigInt, Indian numbering  
- **Flutter-only:** `fromContext` / `of` / `convertWithContext` (locale from `BuildContext`)

---

## Flutter integration

```dart
import 'package:flutter/material.dart';
import 'package:amount_to_word/amount_to_word.dart';

class PriceDisplay extends StatelessWidget {
  final double amount;
  final CurrencyConfig currency;

  const PriceDisplay({super.key, required this.amount, required this.currency});

  @override
  Widget build(BuildContext context) {
    final converter = AmountToWords.fromContext(context);

    return Text(
      converter.convert(amount, currency: currency),
      style: const TextStyle(fontStyle: FontStyle.italic),
    );
  }
}
```

Also available: `AmountToWords.fromLocale('fa')`.

---

## API overview

### `AmountToWords`

| API | Purpose |
|-----|---------|
| `AmountToWords(Language)` | Explicit language |
| `fromLocale([String?])` | Locale string |
| `fromContext(BuildContext)` | Flutter locale |
| `toWords(num, …)` | Cardinals |
| `convert(num, {currency, prefix, suffix, only, …})` | Amount + currency / invoice |
| `toOrdinal(int)` | Ordinals |
| `toMixed` / `convertToMixed` | Digits + scale words |

### Predefined currencies (selection)

`iranianRial`, `iranianToman`, `usDollar`, `euro`, `canadianDollar`, `britishPound`, `saudiRiyal`, `uaeDirham`, `turkishLira`, `indianRupee`, `japaneseYen`, … — see [API docs](https://pub.dev/documentation/amount_to_word/latest/).

### `Language`

```dart
enum Language { fa, en, tr, ar, es, hi }
```

Full reference: [pub.dev documentation](https://pub.dev/documentation/amount_to_word/latest/).

---

## Examples

Runnable samples under [`/example`](example/):

| File | Covers |
|------|--------|
| `example.dart` | Multilingual showcase |
| `basic_usage.dart` | Cardinals FA / EN / TR |
| `currency_usage.dart` | Built-in currencies |
| `extensions_invoice_ordinals.dart` | Extensions, ordinals, invoices |
| `bigint_indian_numbering.dart` | BigInt + Indian scales |
| `multilingual_ar_es_hi.dart` | Arabic, Spanish, Hindi |
| `flutter_integration.dart` | Widget + `fromContext` |
| `mixed_format_example.dart` | Mixed formats |
| `custom_currency.dart` | Custom currency |

```bash
dart pub get
dart run example/example.dart
```

```bash
flutter test
```

---

## Performance

| Metric | Detail |
|--------|--------|
| Complexity | O(log n) conversion |
| Dependencies | Flutter SDK only (no `intl`) |
| Network | Fully offline |
| Reuse | Keep one `AmountToWords` instance per language |

### Compared to typical alternatives

| | **amount_to_word** | Typical packages |
|--|--------------------|------------------|
| Languages | **6** | 1–2 |
| Currencies | **24** + custom | Few / none |
| Invoice options | Yes | Rare |
| Indian numbering + BigInt | Yes | Rare |
| Flutter locale helper | Yes | Often missing |

---

## Contributing

Bug reports and PRs are welcome:

1. Open an [issue](https://github.com/ialirezairanmanesh/amount_to_word/issues) for bugs or language/currency requests  
2. For new languages: extend `Language`, add a `ConverterBase` implementation, update currencies + tests + docs  
3. For new currencies: add `CurrencyConfig`, register in `getAllCurrencies()`, cover with tests  

Changelog: [CHANGELOG.md](CHANGELOG.md)

---

## Support & star

| | |
|---|---|
| 📦 **pub.dev** | [amount_to_word](https://pub.dev/packages/amount_to_word) |
| 📖 **Docs** | [API reference](https://pub.dev/documentation/amount_to_word/latest/) |
| 🐛 **Issues** | [GitHub Issues](https://github.com/ialirezairanmanesh/amount_to_word/issues) |
| 💬 **Discussions** | [GitHub Discussions](https://github.com/ialirezairanmanesh/amount_to_word/discussions) |

### ⭐ Star this repository

If `amount_to_word` helps your product or side project:

**[→ Star on GitHub](https://github.com/ialirezairanmanesh/amount_to_word)**

Stars improve discoverability on GitHub and pub.dev, encourage contributions, and signal that multilingual amount-to-words tooling matters to the Flutter community. One click makes a real difference.

[![Star History Chart](https://api.star-history.com/svg?repos=ialirezairanmanesh/amount_to_word&type=Date)](https://star-history.com/#ialirezairanmanesh/amount_to_word&Date)

---

## Use cases

- Invoices & receipts (legal amount-in-words lines)  
- Banking / fintech UIs  
- E-commerce order summaries  
- Multilingual accounting & ERP  
- Government / education number systems  

---

## Supported by

Built and battle-tested with **[Fida Invoice](https://factorapp.ir/)** — a professional invoice app for Iran (branding, stamps, auto calculations, export).

[Get Fida Invoice on Google Play](https://play.google.com/store/apps/details?id=com.MohammadHosseinShabani.factor)

---

## License

MIT — see [LICENSE](LICENSE).

---

**Convert any amount to words. Ship invoices users can trust.**  
If you found this useful → **[⭐ Star the repo](https://github.com/ialirezairanmanesh/amount_to_word)** · **[👍 Like on pub.dev](https://pub.dev/packages/amount_to_word)**
