# Amount to Words

A comprehensive Flutter package for converting numbers and amounts to words in multiple languages with full currency support.

[![Pub Package](https://img.shields.io/pub/v/amount_to_word.svg)](https://pub.dev/packages/amount_to_word)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/ialirezairanmanesh/amount_to_word.svg)](https://github.com/ialirezairanmanesh/amount_to_word)
[![GitHub issues](https://img.shields.io/github/issues/ialirezairanmanesh/amount_to_word.svg)](https://github.com/ialirezairanmanesh/amount_to_word/issues)

## 🌟 Overview

Transform numbers into human-readable text across multiple languages and currencies. Perfect for invoices, receipts, financial applications, and any app that needs to display amounts in words.

### 🎯 Key Highlights

- **23 Currencies**: Iranian, major, MENA, plus GBP/AUD/NZD/CHF/JPY/CNY/INR/KRW/PKR/BDT
- **6 Languages**: Persian, English, Turkish, Arabic, Spanish, Hindi with native grammar rules
- **Extensions**: `123.toWords()`, `1.toOrdinal()`, `BigInt.toWords()`, rich numeric strings
- **Invoice helpers**: `prefix` / `suffix` / `only` / `ignoreZeroCurrency`
- **Indian numbering** & **BigInt** for large amounts (opt-in / additive APIs)
- **Backward compatible**: Existing `^2.0.x`–`^2.4.x` APIs keep working

## Features

- ✅ **Multi-language Support**: Persian (Farsi), English, Turkish, Arabic, Spanish, and Hindi
- ✅ **Currency Integration**: Major, MENA, and Asia-Pacific currencies with optional ISO `code`
- ✅ **Extension Methods**: Convert directly from `num` / `int` / `BigInt` / numeric `String`
- ✅ **Ordinals**: `toOrdinal()` separate from cardinals
- ✅ **Invoice Options**: `prefix`, `suffix`, `only`, `ignoreZeroCurrency`
- ✅ **Negatives**: Opt-in via `allowNegative: true` (default still throws)
- ✅ **Indian Numbering**: Opt-in lakh / crore scales via `NumberingSystem.indian`
- ✅ **BigInt Support**: `toWordsBigInt` for values beyond safe `num` precision
- ✅ **Multiple Number Formats**: Words, Mixed (digits + words), Language digits, Latin digits
- ✅ **Automatic Localization**: Integrates seamlessly with Flutter's localization system
- ✅ **Extensible Architecture**: Easy to add new languages and currencies
- ✅ **Smart Pluralization**: Handles singular/plural forms correctly for each language
- ✅ **Comprehensive Testing**: Compatibility baseline + language coverage
- ✅ **Null Safety**: Full null safety support

## Supported Languages

| Language | Code | Cardinal | Currency | Mixed |
|----------|------|----------|----------|-------|
| Persian  | `fa` | ✅ | ✅ | ✅ |
| English  | `en` | ✅ | ✅ | ✅ |
| Turkish  | `tr` | ✅ | ✅ | ✅ |
| Arabic   | `ar` | ✅ | ✅ | ✅ |
| Spanish  | `es` | ✅ | ✅ | ✅ |
| Hindi    | `hi` | ✅ | ✅ | ✅ |

## 💰 Supported Currencies

| Currency | Decimals | Persian | English | Turkish | Example |
|----------|----------|---------|---------|---------|---------|
| **Iranian Rial** | ❌ | ریال | rial | rial | ۱,۰۰۰,۰۰۰ ریال |
| **Iranian Toman** | ❌ | تومان | toman | toman | ۱۰۰,۰۰۰ تومان |
| **US Dollar** | ✅ | دلار/سنت | dollar/cent | dolar/sent | $123.45 |
| **Euro** | ✅ | یورو/سنت | euro/cent | euro/sent | €89.99 |
| **Canadian Dollar** | ✅ | دلار کانادا/سنت | canadian dollar/cent | kanada doları/sent | C$1,234.56 |
| **Turkish Lira** | ✅ | لیر/قروش | lira/kurus | lira/kuruş | ₺567.89 |
| **Afghan Afghani** | ❌ | افغانی | afghani | afgani | ۵۰,۰۰۰ افغانی |
| **Saudi Riyal** | ✅ | ریال سعودی/هلله | saudi riyal/halala | — | ﷼250.50 |
| **UAE Dirham** | ✅ | درهم امارات/فلس | uae dirham/fils | — | د.إ |
| **Qatari Riyal** | ✅ | ریال قطر | qatari riyal | — | — |
| **Kuwaiti Dinar** | ✅ (1000) | دینار کویت/فلس | kuwaiti dinar/fils | — | — |
| **Iraqi Dinar** | ✅ (1000) | دینار عراق/فلس | iraqi dinar/fils | — | — |
| **Egyptian Pound** | ✅ | پوند مصر/قرش | egyptian pound/piastre | — | — |
| **British Pound** | ✅ | پوند/پنس | pound/penny | sterlin/peni | £10.50 |
| **Australian Dollar** | ✅ | دلار استرالیا | australian dollar | — | A$ |
| **NZ Dollar** | ✅ | دلار نیوزیلند | new zealand dollar | — | NZ$ |
| **Swiss Franc** | ✅ | فرانک سوئیس | swiss franc | — | CHF |
| **Japanese Yen** | ❌ | ین | yen | yen | ¥ |
| **Chinese Yuan** | ✅ | یوان/فن | yuan/fen | — | CN¥ |
| **Indian Rupee** | ✅ | روپیه هند | indian rupee/paise | — | ₹ |
| **Korean Won** | ❌ | وون | won | won | ₩ |
| **Pakistani Rupee** | ✅ | روپیه پاکستان | pakistani rupee | — | — |
| **Bangladeshi Taka** | ✅ | تاکا | taka/poisha | — | — |

### 🔍 Currency Details

- **Iranian Currencies**: Rial and Toman (no decimal support as per local usage)
- **Major International**: USD, EUR, CAD, GBP, AUD, NZD, CHF with full decimal support
- **MENA**: SAR, AED, QAR, KWD, IQD, EGP
- **Asia**: JPY, CNY, INR, KRW, PKR, BDT
- **Regional**: Turkish Lira and Afghan Afghani
- **ISO codes**: Optional `code` on `CurrencyConfig` + `getByCode('INR')`
- **Custom Currencies**: Easy to add your own currency configurations

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  amount_to_word: ^2.5.0
```

Then run:

```bash
flutter pub get
```

## Number Formats

This package supports multiple number display formats:

| Format | Description | Persian Example | English Example | Turkish Example |
|--------|-------------|-----------------|-----------------|-----------------|
| **Words** | Pure text format | دو هزار و پانصد و شصت و شش | two thousand five hundred sixty-six | iki bin beş yüz altmış altı |
| **Mixed** | Digits + scale words | ۲ هزار و ۵۶۶ | 2 thousand 566 | 2 bin 566 |
| **Language Digits** | Native numerals | ۲,۵۶۶ | 2,566 | 2,566 |
| **Latin Digits** | Latin numerals | 2,566 | 2,566 | 2,566 |

## 🚀 Quick Start

### Basic Number Conversion

```dart
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  // Create converter for specific language
  final persianConverter = AmountToWords(Language.fa);
  final englishConverter = AmountToWords(Language.en);
  final turkishConverter = AmountToWords(Language.tr);
  final arabicConverter = AmountToWords(Language.ar);
  final spanishConverter = AmountToWords(Language.es);
  
  // Convert numbers to words
  print(persianConverter.toWords(12345));  
  // Output: دوازده هزار و سیصد و چهل و پنج
  
  print(englishConverter.toWords(12345));  
  // Output: twelve thousand three hundred forty-five
  
  print(turkishConverter.toWords(12345));  
  // Output: on iki bin üç yüz kırk beş

  print(arabicConverter.toWords(21));
  // Output: واحد و عشرون

  print(spanishConverter.toWords(21));
  // Output: veintiuno

  final hindiConverter = AmountToWords(Language.hi);
  print(hindiConverter.toWords(21));
  // Output: इक्कीस
}
```

### Extension Methods (2.1+)

```dart
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  print(123.toWords()); // one hundred twenty-three
  print(25.toWords(language: Language.fa)); // بیست و پنج
  print(21.toWords(language: Language.ar)); // واحد و عشرون
  print(21.toWords(language: Language.es)); // veintiuno
  print(21.toWords(language: Language.hi)); // इक्कीस

  print(12.5.toCurrency(currency: CurrencyConfig.usDollar));
  // twelve dollars and fifty cents
  print(1.5.toCurrency(language: Language.es, currency: CurrencyConfig.usDollar));
  // un dólar con cincuenta centavos
  print(1.5.toCurrency(language: Language.hi, currency: CurrencyConfig.indianRupee));
  // एक रुपया और पचास पैसे

  print(100.toCurrency(
    language: Language.ar,
    currency: CurrencyConfig.saudiRiyal,
  ));

  // Persian / Arabic-Indic digit strings
  print('۲۵'.toWords(language: Language.fa));
  print('١٢'.toWords(language: Language.ar));
}
```

### Indian numbering & BigInt (2.2+)

```dart
// Opt-in Indian scales (lakh / crore)
print(100000.toWords(numberingSystem: NumberingSystem.indian)); // one lakh
print(AmountToWords(Language.en).toWords(
  1234567,
  numberingSystem: NumberingSystem.indian,
)); // twelve lakh thirty-four thousand five hundred sixty-seven

// BigInt for values beyond safe double precision
print(BigInt.parse('1000000000000000000').toWords()); // one quintillion
print('100000'.toWordsBigInt(numberingSystem: NumberingSystem.indian)); // one lakh

// Lookup by ISO code
print(CurrencyConfig.getByCode('GBP')!.getMainUnit(Language.en)); // pound
```

### Ordinals, negatives & invoices (2.3+)

```dart
print(1.toOrdinal()); // first
print(21.toOrdinal(language: Language.fa)); // بیست و یکم

print((-5).toWords(allowNegative: true)); // minus five
print((-5).toWords(language: Language.fa, allowNegative: true)); // منفی پنج

print(AmountToWords(Language.en).convert(
  100,
  currency: CurrencyConfig.usDollar,
  prefix: 'Amount: ',
  only: true,
));
// Amount: one hundred dollars only

print('1 234,56'.toWords()); // European-style string
print('+۲۵'.toWords(language: Language.fa)); // بیست و پنج
```

### 💡 Real-World Examples

```dart
// Invoice amounts
final invoiceAmount = 1250.75;
final converter = AmountToWords(Language.en);

print(converter.convert(invoiceAmount, currency: CurrencyConfig.usDollar));
// Output: one thousand two hundred fifty dollars and seventy-five cents

// Persian invoice
final persianConverter = AmountToWords(Language.fa);
print(persianConverter.convert(1000000, currency: CurrencyConfig.iranianToman));
// Output: یک میلیون تومان

// Turkish price
final turkishConverter = AmountToWords(Language.tr);
print(turkishConverter.convert(89.99, currency: CurrencyConfig.euro));
// Output: seksen dokuz euro ve doksan dokuz sent
```

### Currency Conversion

```dart
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  final converter = AmountToWords(Language.en);
  
  // US Dollar with proper pluralization
  print(converter.convert(1, currency: CurrencyConfig.usDollar));
  // Output: one dollar
  
  print(converter.convert(5.99, currency: CurrencyConfig.usDollar));
  // Output: five dollars and ninety-nine cents
  
  // Iranian currencies (no decimals)
  print(converter.convert(1000, currency: CurrencyConfig.iranianToman));
  // Output: one thousand toman
}
```

### Mixed Format (Digits + Words)

The mixed format combines digits with scale words for a more compact and readable representation:

```dart
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  final faConverter = AmountToWords(Language.fa);
  final enConverter = AmountToWords(Language.en);
  final trConverter = AmountToWords(Language.tr);
  
  final number = 2566;
  
  // Persian mixed format
  print(faConverter.toMixed(number));
  // Output: ۲ هزار و ۵۶۶
  
  // English mixed format
  print(enConverter.toMixed(number));
  // Output: 2 thousand 566
  
  // Turkish mixed format
  print(trConverter.toMixed(number));
  // Output: 2 bin 566
  
  // With currency
  print(faConverter.convertToMixed(2566.75, currency: CurrencyConfig.usDollar));
  // Output: ۲ هزار و ۵۶۶ دلار و ۷۵ سنت
  
  print(enConverter.convertToMixed(2566.75, currency: CurrencyConfig.usDollar));
  // Output: 2 thousand 566 dollars and 75 cents
}
```

### Number Format Configuration

Customize the display format with `NumberFormatConfig`:

```dart
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  final converter = AmountToWords(Language.fa);
  
  // Mixed format configuration
  final mixedConfig = NumberFormatConfig(
    format: NumberFormat.mixed,
    mixedFormatThreshold: 100, // Numbers below this use pure words
  );
  
  print(converter.toMixed(95));  // پنج و نود (below threshold)
  print(converter.toMixed(2566, formatConfig: mixedConfig));  // ۲ هزار و ۵۶۶
  
  // Language digits with commas
  final digitConfig = NumberFormatConfig(
    format: NumberFormat.languageDigits,
    addCommas: true,
  );
  
  print(NumberFormatter.formatLanguageNumber(1234567, Language.fa, addCommas: true));
  // Output: ۱,۲۳۴,۵۶۷
}
```

### Flutter Integration with Auto-Detection

```dart
import 'package:flutter/material.dart';
import 'package:amount_to_word/amount_to_word.dart';

class PriceDisplay extends StatelessWidget {
  final double amount;
  final CurrencyConfig currency;
  
  const PriceDisplay({required this.amount, required this.currency});
  
  @override
  Widget build(BuildContext context) {
    // Automatically detects language from app locale
    final converter = AmountToWords.fromContext(context);
    
    return Column(
      children: [
        Text('$amount'),
        Text(
          converter.convert(amount, currency: currency),
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}
```

## Advanced Usage

### Custom Currency Configuration

```dart
// Create custom currency
final bitcoin = CurrencyConfig(
  mainUnits: {
    Language.en: 'bitcoin',
    Language.fa: 'بیت‌کوین',
    Language.tr: 'bitcoin',
  },
  subUnits: {
    Language.en: 'satoshi',
    Language.fa: 'ساتوشی',
    Language.tr: 'satoshi',
  },
  subUnitInMainUnit: 100000000, // 100M satoshis = 1 bitcoin
);

final converter = AmountToWords(Language.en);
print(converter.convert(1.5, currency: bitcoin));
// Output: one bitcoin and fifty million satoshis
```

### Adding New Languages to Existing Currencies

```dart
// Extend existing currency with new language support
final usdWithArabic = CurrencyConfig.usDollar.addLanguage(
  Language.en, // Using English as placeholder for new language
  'dollar (arabic)',
  'cent (arabic)',
);

// Use the extended currency
final result = converter.convert(100.50, currency: usdWithArabic);
```

### Integration with App's Currency System

```dart
// Map your app's currency enum to package currencies
enum AppCurrency { rial, toman, dollar, euro, lira }

CurrencyConfig getCurrencyConfig(AppCurrency appCurrency) {
  return CurrencyConfig.getByAppCurrency(appCurrency);
}

// Usage
final config = getCurrencyConfig(AppCurrency.dollar);
final result = converter.convert(amount, currency: config);
```

## API Reference

### AmountToWords Class

#### Constructors

- `AmountToWords(Language language)` - Create converter for specific language
- `AmountToWords.fromLocale([String? localeCode])` - Auto-detect from locale code
- `AmountToWords.fromContext(BuildContext context)` - Auto-detect from Flutter context

#### Methods

- `String toWords(num number, {allowNegative, decimalPlaces, …})` - Cardinals (no currency)
- `String convert(num amount, {CurrencyConfig? currency, prefix, suffix, only, ignoreZeroCurrency, allowNegative, …})` - Amount with currency / invoice options
- `String toOrdinal(int number)` - Ordinal words
- `String integerToWords(int number)` - Convert integer only
- `bool isValidNumber(num number)` - Check if number is in supported range

#### Properties

- `Language language` - Current language
- `String conjunctionWord` - Conjunction word for current language ("و", "and", "ve")

### CurrencyConfig Class

#### Constructors

- `CurrencyConfig({required Map<Language, String> mainUnits, Map<Language, String>? subUnits, int subUnitInMainUnit = 100, String? code})`

#### Methods

- `String getMainUnit(Language language, {int count = 1})` - Get main unit with pluralization
- `String? getSubUnit(Language language, {int count = 1})` - Get sub unit with pluralization
- `CurrencyConfig addLanguage(Language language, String mainUnit, [String? subUnit])` - Add new language support
- `CurrencyConfig? getByCode(String code)` - Lookup by ISO-style code

#### Properties

- `bool hasSubUnit` - Whether currency supports decimal amounts
- `int subUnitInMainUnit` - Conversion ratio (default: 100)
- `String? code` - Optional ISO-style currency code

#### Predefined Currencies

- Iranian: `iranianRial`, `iranianToman`
- Major: `usDollar`, `euro`, `canadianDollar`, `britishPound`, `australianDollar`, `newZealandDollar`, `swissFranc`
- MENA: `saudiRiyal`, `uaeDirham`, `qatariRiyal`, `kuwaitiDinar`, `iraqiDinar`, `egyptianPound`
- Asia: `japaneseYen`, `chineseYuan`, `indianRupee`, `southKoreanWon`, `pakistaniRupee`, `bangladeshiTaka`
- Regional: `turkishLira`, `afghanAfghani`

### Language Enum

```dart
enum Language {
  fa('fa', 'Persian'),
  en('en', 'English'),
  tr('tr', 'Turkish'),
  ar('ar', 'Arabic'),
  es('es', 'Spanish'),
  hi('hi', 'Hindi');
}
```

#### Methods

- `static Language? fromCode(String code)` - Get language from code
- `String get code` - Language code ('fa', 'en', 'tr', 'ar', 'es', 'hi')
- `String get name` - Language display name

## Pluralization Rules

### English
- Regular: `dollar` → `dollars`, `cent` → `cents`
- Y-ending: `penny` → `pennies`
- S/SH/CH/X/Z-ending: `lira` → `liras`

### Spanish
- Noun + adjective compounds: `dólar canadiense` → `dólares canadienses`
- Apocope before units: `uno` → `un` / `una`, `veintiuno` → `veintiún` / `veintiuna`

### Hindi
- `रुपया` → `रुपये`, `पैसा` → `पैसे` (other units usually unchanged)

### Persian & Turkish
- No pluralization for currency units (grammatically correct)

## Number Range Support

- **Minimum**: 0 (or negatives with `allowNegative: true`)
- **Maximum**: 999,999,999,999,999 (quadrillion range); larger via BigInt APIs
- **Decimal Places**: Default 2; opt-in `decimalPlaces`; currencies follow `subUnitInMainUnit`
- **Negative Numbers**: Throw by default; use `allowNegative: true` for words (`minus` / `منفی` / …)

## Error Handling

```dart
try {
  final result = converter.toWords(-100); // Throws ArgumentError
} catch (e) {
  print('Error: $e');
}

// Or convert negatives explicitly:
print(converter.toWords(-100, allowNegative: true)); // minus one hundred

try {
  final result = converter.toWords(1e20); // Out of range
} catch (e) {
  print('Error: $e');
}
```

## ⚡ Performance & Comparison

### Performance Metrics

| Metric | Value | Description |
|--------|-------|-------------|
| **Speed** | O(log n) | Logarithmic complexity for number conversion |
| **Memory** | < 2MB | Minimal memory footprint |
| **Dependencies** | 0 | Pure Dart implementation |
| **Network** | Offline | No internet connection required |
| **Caching** | Built-in | Language converters are reusable |

### 🏆 Why Choose This Package?

| Feature | This Package | Alternatives |
|---------|--------------|--------------|
| **Languages** | 3 (Persian, English, Turkish) | Usually 1-2 |
| **Currencies** | 7 predefined + custom | Limited or none |
| **Pluralization** | Smart, language-aware | Basic or missing |
| **Formats** | 4 different formats | Usually 1-2 |
| **Maintenance** | Active development | Often abandoned |
| **Documentation** | Comprehensive | Basic |
| **Testing** | 100% coverage | Limited |

## Testing

Run tests:

```bash
flutter test
```

The package includes comprehensive tests covering:
- All number ranges and edge cases
- Currency conversion accuracy
- Pluralization rules
- Language detection
- Error conditions
- Performance benchmarks

## Examples

Check the `/example` directory for complete working examples:

- `basic_usage.dart` - Simple number conversion
- `currency_usage.dart` - Currency examples with all supported currencies
- `flutter_integration.dart` - Complete Flutter app example
- `custom_currency.dart` - Advanced currency customization

## Contributing

Contributions are welcome! Please read our [Contributing Guide](CONTRIBUTING.md) for details.

### Adding New Languages

1. Add language to `Language` enum in `language_enum.dart`
2. Create new converter class extending `ConverterBase`
3. Add language support to all predefined currencies
4. Add comprehensive tests
5. Update documentation

### Adding New Currencies

1. Define currency in `CurrencyConfig` with all supported languages
2. Add to `getAllCurrencies()` method
3. Add tests in `currency_config_test.dart`
4. Update documentation

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history and migration guides.

## 🆘 Support

- 📧 **Issues**: [GitHub Issues](https://github.com/ialirezairanmanesh/amount_to_word/issues)
- 📖 **Documentation**: [API Documentation](https://pub.dev/documentation/amount_to_word/latest/)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/ialirezairanmanesh/amount_to_word/discussions)
- ⭐ **Star**: [GitHub Repository](https://github.com/ialirezairanmanesh/amount_to_word)

## 🎯 Use Cases

- **Financial Apps**: Invoices, receipts, banking applications
- **E-commerce**: Product pricing, order summaries
- **Accounting**: Financial reports, expense tracking
- **Multilingual Apps**: International applications with currency support
- **Government**: Official documents, tax forms
- **Education**: Language learning, number systems

---

## 🏢 Supported by

This package is proudly supported by **[Fida Invoice](https://cafebazaar.ir/app/com.MohammadHosseinShabani.factor)** - The most professional and user-friendly invoice application in Iran.

**Fida Invoice** is an award-winning invoice application that makes creating professional invoices simple, fast, and hassle-free. With features like:

- 🎨 **Custom Branding**: Add your logo, corporate colors, and custom headers
- 🔏 **Legal Validity**: Add stamps and signatures directly from the app
- ✅ **Automatic Calculations**: Shipping costs, discounts, deposits, and customer debts
- ✏️ **Real-time Editing**: Quick price, quantity, and calculation changes
- ➕ **Custom Invoices**: Add or remove rows as needed
- 📁 **Smart Storage**: Save and retrieve frequently used invoices
- 📤 **Professional Export**: Image or text output for easy sharing

Download **Fida Invoice** from [Cafe Bazaar](https://cafebazaar.ir/app/com.MohammadHosseinShabani.factor) and experience the future of invoice management!

---

Made with ❤️ for the Flutter community