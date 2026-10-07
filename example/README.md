# Examples

Run any example with Dart after resolving package dependencies from the repo root:

```bash
dart pub get
dart run example/example.dart
```

## Samples

| File | Covers |
|------|--------|
| `example.dart` | Quick multilingual showcase (pub.dev entry) |
| `basic_usage.dart` | Cardinals in FA / EN / TR |
| `currency_usage.dart` | Built-in currencies |
| `custom_currency.dart` | Defining a custom currency |
| `mixed_format_example.dart` | Mixed digit + word formats |
| `extensions_invoice_ordinals.dart` | Extensions, ordinals, invoice options, negatives |
| `bigint_indian_numbering.dart` | BigInt + Indian (lakh/crore) numbering |
| `multilingual_ar_es_hi.dart` | Arabic, Spanish, Hindi |
| `flutter_integration.dart` | Flutter widget + `fromContext` locale detection |

Flutter sketch:

```bash
flutter pub get
# Open / run `example/flutter_integration.dart` from a Flutter host app,
# or paste the widget into your project.
```
