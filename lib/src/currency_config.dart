import 'arabic_unit_forms.dart';
import 'language_enum.dart';

/// Configuration for currency units with multi-language support
class CurrencyConfig {
  /// Map of main currency units for each language
  final Map<Language, String> mainUnits;

  /// Map of sub currency units for each language - null if currency doesn't use decimals
  final Map<Language, String>? subUnits;

  /// Number of sub units in main unit (default: 100)
  final int subUnitInMainUnit;

  /// Optional ISO-style currency code (e.g. `USD`, `GBP`). Additive; null by default.
  final String? code;

  /// Optional Arabic dual/plural forms of the main unit. When set, Arabic
  /// output agrees the noun with the number (ديناران، ثلاثة دنانير، …);
  /// otherwise `mainUnits[Language.ar]` is used as-is.
  final ArabicUnitForms? arabicMainForms;

  /// Optional Arabic dual/plural forms of the sub unit.
  final ArabicUnitForms? arabicSubForms;

  const CurrencyConfig({
    required this.mainUnits,
    this.subUnits,
    this.subUnitInMainUnit = 100,
    this.code,
    this.arabicMainForms,
    this.arabicSubForms,
  });

  /// Get main unit for specific language
  String getMainUnit(Language language, {int count = 1}) {
    if (language == Language.ar && arabicMainForms != null) {
      return arabicMainForms!.forCount(count);
    }
    final unit = mainUnits[language] ?? mainUnits[Language.en] ?? 'unknown';
    return _applyPluralization(unit, count, language);
  }

  /// Get sub unit for specific language
  String? getSubUnit(Language language, {int count = 1}) {
    if (subUnits == null) return null;
    if (language == Language.ar && arabicSubForms != null) {
      return arabicSubForms!.forCount(count);
    }
    final unit = subUnits![language] ?? subUnits![Language.en];
    if (unit == null) return null;
    return _applyPluralization(unit, count, language);
  }

  /// Apply pluralization rules based on language and count
  String _applyPluralization(String unit, int count, Language language) {
    switch (language) {
      case Language.en:
        return _englishPluralization(unit, count);
      case Language.es:
        return _spanishPluralization(unit, count);
      case Language.hi:
        return _hindiPluralization(unit, count);
      case Language.tr:
        return _turkishPluralization(unit, count);
      case Language.fa:
      case Language.ar:
        // Persian and Arabic currency labels are stored in the form used as-is.
        // Arabic dual/plural forms come from arabicMainForms / arabicSubForms.
        return unit;
    }
  }

  /// English pluralization rules
  String _englishPluralization(String unit, int count) {
    if (count == 1) return unit;

    if (unit.endsWith('y')) {
      return '${unit.substring(0, unit.length - 1)}ies';
    } else if (unit.endsWith('s') ||
        unit.endsWith('sh') ||
        unit.endsWith('ch') ||
        unit.endsWith('x') ||
        unit.endsWith('z')) {
      return '${unit}es';
    } else {
      return '${unit}s';
    }
  }

  /// Turkish pluralization (generally no change needed for currency units)
  String _turkishPluralization(String unit, int count) {
    return unit;
  }

  /// Spanish pluralization for currency unit labels.
  /// Pluralizes each word so "dólar canadiense" → "dólares canadienses".
  String _spanishPluralization(String unit, int count) {
    if (count == 1) return unit;
    return unit.split(' ').map(_spanishPluralizeWord).join(' ');
  }

  String _spanishPluralizeWord(String word) {
    if (word.isEmpty) return word;
    final lower = word.toLowerCase();
    if (lower == 'yen' || lower == 'won') return '${word}es';
    if (lower.endsWith('z')) {
      return '${word.substring(0, word.length - 1)}ces';
    }
    // neozelandés → neozelandeses
    if (lower.endsWith('és')) {
      return '${word.substring(0, word.length - 2)}eses';
    }
    final last = lower[lower.length - 1];
    // a/e/o (+ accents): +s ; i/u/í/ú and consonants: +es
    if ('aeoáéó'.contains(last)) return '${word}s';
    return '${word}es';
  }

  /// Hindi plurals for currency nouns (रुपया→रुपये, पैसा→पैसे).
  String _hindiPluralization(String unit, int count) {
    if (count == 1) return unit;
    const plurals = {
      'रुपया': 'रुपये',
      'पैसा': 'पैसे',
      'भारतीय रुपया': 'भारतीय रुपये',
      'पाकिस्तानी रुपया': 'पाकिस्तानी रुपये',
    };
    if (plurals.containsKey(unit)) return plurals[unit]!;
    // Compound: pluralize last token if known (e.g. "भारतीय रुपया")
    final parts = unit.split(' ');
    if (parts.length > 1 && plurals.containsKey(parts.last)) {
      parts[parts.length - 1] = plurals[parts.last]!;
      return parts.join(' ');
    }
    return unit;
  }

  /// Get main unit by language code
  String getMainUnitByCode(String languageCode, {int count = 1}) {
    final language = Language.fromCode(languageCode) ?? Language.en;
    return getMainUnit(language, count: count);
  }

  /// Get sub unit by language code
  String? getSubUnitByCode(String languageCode, {int count = 1}) {
    final language = Language.fromCode(languageCode) ?? Language.en;
    return getSubUnit(language, count: count);
  }

  // Backward compatibility - deprecated getters
  @Deprecated('Use getMainUnit(Language.fa) instead')
  String get mainUnit => getMainUnit(Language.fa);

  @Deprecated('Use getSubUnit(Language.fa) instead')
  String? get subUnit => getSubUnit(Language.fa);

  /// Currency configurations based on app's predefined currencies

  // Iranian Rial (Currency.rial) - no decimals
  static const iranianRial = CurrencyConfig(
    code: 'IRR',
    mainUnits: {
      Language.fa: 'ریال',
      Language.en: 'rial',
      Language.tr: 'rial',
      Language.ar: 'ريال إيراني',
      Language.es: 'rial iraní',
      Language.hi: 'ईरानी रियाल',
    },
  );

  // Iranian Toman (Currency.toman) - no decimals
  static const iranianToman = CurrencyConfig(
    code: 'IRT',
    mainUnits: {
      Language.fa: 'تومان',
      Language.en: 'toman',
      Language.tr: 'toman',
      Language.ar: 'تومان',
      Language.es: 'toman',
      Language.hi: 'तोमान',
    },
  );

  // US Dollar (Currency.dollar)
  static const usDollar = CurrencyConfig(
    code: 'USD',
    mainUnits: {
      Language.fa: 'دلار',
      Language.en: 'dollar',
      Language.tr: 'dolar',
      Language.ar: 'دولار أمريكي',
      Language.es: 'dólar',
      Language.hi: 'अमेरिकी डॉलर',
    },
    subUnits: {
      Language.fa: 'سنت',
      Language.en: 'cent',
      Language.tr: 'sent',
      Language.ar: 'سنت',
      Language.es: 'centavo',
      Language.hi: 'सेंट',
    },
    subUnitInMainUnit: 100,
  );

  // Euro (Currency.euro)
  static const euro = CurrencyConfig(
    code: 'EUR',
    mainUnits: {
      Language.fa: 'یورو',
      Language.en: 'euro',
      Language.tr: 'euro',
      Language.ar: 'يورو',
      Language.es: 'euro',
      Language.hi: 'यूरो',
    },
    subUnits: {
      Language.fa: 'سنت',
      Language.en: 'cent',
      Language.tr: 'sent',
      Language.ar: 'سنت',
      Language.es: 'céntimo',
      Language.hi: 'सेंट',
    },
    subUnitInMainUnit: 100,
  );

  // Canadian Dollar (Currency.cad)
  static const canadianDollar = CurrencyConfig(
    code: 'CAD',
    mainUnits: {
      Language.fa: 'دلار کانادا',
      Language.en: 'canadian dollar',
      Language.tr: 'kanada doları',
      Language.ar: 'دولار كندي',
      Language.es: 'dólar canadiense',
      Language.hi: 'कनाडाई डॉलर',
    },
    subUnits: {
      Language.fa: 'سنت',
      Language.en: 'cent',
      Language.tr: 'sent',
      Language.ar: 'سنت',
      Language.es: 'centavo',
      Language.hi: 'सेंट',
    },
    subUnitInMainUnit: 100,
  );

  // Turkish Lira (Currency.lira)
  static const turkishLira = CurrencyConfig(
    code: 'TRY',
    mainUnits: {
      Language.fa: 'لیر',
      Language.en: 'lira',
      Language.tr: 'lira',
      Language.ar: 'ليرة تركية',
      Language.es: 'lira turca',
      Language.hi: 'तुर्की लीरा',
    },
    subUnits: {
      Language.fa: 'قروش',
      Language.en: 'kurus',
      Language.tr: 'kuruş',
      Language.ar: 'قرش',
      Language.es: 'kuruş',
      Language.hi: 'कुरूश',
    },
    subUnitInMainUnit: 100,
  );

  // Afghan Afghani (Currency.afghani) - no decimals
  static const afghanAfghani = CurrencyConfig(
    code: 'AFN',
    mainUnits: {
      Language.fa: 'افغانی',
      Language.en: 'afghani',
      Language.tr: 'afgani',
      Language.ar: 'أفغاني',
      Language.es: 'afgani',
      Language.hi: 'अफ़गानी',
    },
  );

  // --- MENA currencies (Phase 1) ---

  /// Saudi Riyal (SAR)
  static const saudiRiyal = CurrencyConfig(
    code: 'SAR',
    mainUnits: {
      Language.fa: 'ریال سعودی',
      Language.en: 'saudi riyal',
      Language.tr: 'suudi riyali',
      Language.ar: 'ريال سعودي',
      Language.es: 'riyal saudí',
      Language.hi: 'सऊदी रियाल',
    },
    subUnits: {
      Language.fa: 'هلله',
      Language.en: 'halala',
      Language.tr: 'halala',
      Language.ar: 'هللة',
      Language.es: 'halala',
      Language.hi: 'हलाला',
    },
    subUnitInMainUnit: 100,
  );

  /// UAE Dirham (AED)
  static const uaeDirham = CurrencyConfig(
    code: 'AED',
    mainUnits: {
      Language.fa: 'درهم امارات',
      Language.en: 'uae dirham',
      Language.tr: 'bae dirhemi',
      Language.ar: 'درهم إماراتي',
      Language.es: 'dírham emiratí',
      Language.hi: 'यूएई दिरहम',
    },
    subUnits: {
      Language.fa: 'فلس',
      Language.en: 'fils',
      Language.tr: 'fils',
      Language.ar: 'فلس',
      Language.es: 'fils',
      Language.hi: 'फिल्स',
    },
    subUnitInMainUnit: 100,
  );

  /// Qatari Riyal (QAR)
  static const qatariRiyal = CurrencyConfig(
    code: 'QAR',
    mainUnits: {
      Language.fa: 'ریال قطر',
      Language.en: 'qatari riyal',
      Language.tr: 'katar riyali',
      Language.ar: 'ريال قطري',
      Language.es: 'riyal catarí',
      Language.hi: 'क़तरी रियाल',
    },
    subUnits: {
      Language.fa: 'درهم',
      Language.en: 'dirham',
      Language.tr: 'dirhem',
      Language.ar: 'درهم',
      Language.es: 'dírham',
      Language.hi: 'दिरहम',
    },
    subUnitInMainUnit: 100,
  );

  /// Kuwaiti Dinar (KWD) — 1000 fils
  static const kuwaitiDinar = CurrencyConfig(
    code: 'KWD',
    mainUnits: {
      Language.fa: 'دینار کویت',
      Language.en: 'kuwaiti dinar',
      Language.tr: 'kuveyt dinarı',
      Language.ar: 'دينار كويتي',
      Language.es: 'dinar kuwaití',
      Language.hi: 'कुवैती दिनार',
    },
    subUnits: {
      Language.fa: 'فلس',
      Language.en: 'fils',
      Language.tr: 'fils',
      Language.ar: 'فلس',
      Language.es: 'fils',
      Language.hi: 'फिल्स',
    },
    subUnitInMainUnit: 1000,
  );

  /// Iraqi Dinar (IQD) — 1000 fils
  static const iraqiDinar = CurrencyConfig(
    code: 'IQD',
    mainUnits: {
      Language.fa: 'دینار عراق',
      Language.en: 'iraqi dinar',
      Language.tr: 'irak dinarı',
      Language.ar: 'دينار عراقي',
      Language.es: 'dinar iraquí',
      Language.hi: 'इराकी दिनार',
    },
    subUnits: {
      Language.fa: 'فلس',
      Language.en: 'fils',
      Language.tr: 'fils',
      Language.ar: 'فلس',
      Language.es: 'fils',
      Language.hi: 'फिल्स',
    },
    subUnitInMainUnit: 1000,
  );

  /// Libyan Dinar (LYD) — 1000 dirhams, with Arabic dual/plural forms
  static const libyanDinar = CurrencyConfig(
    code: 'LYD',
    mainUnits: {
      Language.fa: 'دینار لیبی',
      Language.en: 'libyan dinar',
      Language.tr: 'libya dinarı',
      Language.ar: 'دينار ليبي',
      Language.es: 'dinar libio',
      Language.hi: 'लीबियाई दिनार',
    },
    subUnits: {
      Language.fa: 'درهم',
      Language.en: 'dirham',
      Language.tr: 'dirhem',
      Language.ar: 'درهم',
      Language.es: 'dírham',
      Language.hi: 'दिरहम',
    },
    subUnitInMainUnit: 1000,
    arabicMainForms: ArabicUnitForms(
      singular: 'دينار ليبي',
      dual: 'ديناران ليبيان',
      plural: 'دنانير ليبية',
      accusative: 'ديناراً ليبياً',
    ),
    arabicSubForms: ArabicUnitForms(
      singular: 'درهم',
      dual: 'درهمان',
      plural: 'دراهم',
      accusative: 'درهماً',
    ),
  );

  /// Egyptian Pound (EGP)
  static const egyptianPound = CurrencyConfig(
    code: 'EGP',
    mainUnits: {
      Language.fa: 'پوند مصر',
      Language.en: 'egyptian pound',
      Language.tr: 'mısır poundu',
      Language.ar: 'جنيه مصري',
      Language.es: 'libra egipcia',
      Language.hi: 'मिस्री पाउंड',
    },
    subUnits: {
      Language.fa: 'قرش',
      Language.en: 'piastre',
      Language.tr: 'kuruş',
      Language.ar: 'قرش',
      Language.es: 'piastra',
      Language.hi: 'पियास्त्र',
    },
    subUnitInMainUnit: 100,
  );

  // --- Phase 2 currencies ---

  /// British Pound Sterling (GBP)
  static const britishPound = CurrencyConfig(
    code: 'GBP',
    mainUnits: {
      Language.fa: 'پوند',
      Language.en: 'pound',
      Language.tr: 'sterlin',
      Language.ar: 'جنيه إسترليني',
      Language.es: 'libra esterlina',
      Language.hi: 'ब्रिटिश पाउंड',
    },
    subUnits: {
      Language.fa: 'پنس',
      Language.en: 'penny',
      Language.tr: 'peni',
      Language.ar: 'بنس',
      Language.es: 'penique',
      Language.hi: 'पेनी',
    },
    subUnitInMainUnit: 100,
  );

  /// Australian Dollar (AUD)
  static const australianDollar = CurrencyConfig(
    code: 'AUD',
    mainUnits: {
      Language.fa: 'دلار استرالیا',
      Language.en: 'australian dollar',
      Language.tr: 'avustralya doları',
      Language.ar: 'دولار أسترالي',
      Language.es: 'dólar australiano',
      Language.hi: 'ऑस्ट्रेलियाई डॉलर',
    },
    subUnits: {
      Language.fa: 'سنت',
      Language.en: 'cent',
      Language.tr: 'sent',
      Language.ar: 'سنت',
      Language.es: 'centavo',
      Language.hi: 'सेंट',
    },
    subUnitInMainUnit: 100,
  );

  /// New Zealand Dollar (NZD)
  static const newZealandDollar = CurrencyConfig(
    code: 'NZD',
    mainUnits: {
      Language.fa: 'دلار نیوزیلند',
      Language.en: 'new zealand dollar',
      Language.tr: 'yeni zelanda doları',
      Language.ar: 'دولار نيوزيلندي',
      Language.es: 'dólar neozelandés',
      Language.hi: 'न्यूज़ीलैंड डॉलर',
    },
    subUnits: {
      Language.fa: 'سنت',
      Language.en: 'cent',
      Language.tr: 'sent',
      Language.ar: 'سنت',
      Language.es: 'centavo',
      Language.hi: 'सेंट',
    },
    subUnitInMainUnit: 100,
  );

  /// Swiss Franc (CHF)
  static const swissFranc = CurrencyConfig(
    code: 'CHF',
    mainUnits: {
      Language.fa: 'فرانک سوئیس',
      Language.en: 'swiss franc',
      Language.tr: 'isviçre frangı',
      Language.ar: 'فرنك سويسري',
      Language.es: 'franco suizo',
      Language.hi: 'स्विस फ़्रैंक',
    },
    subUnits: {
      Language.fa: 'سانتیم',
      Language.en: 'centime',
      Language.tr: 'santim',
      Language.ar: 'سنتيم',
      Language.es: 'céntimo',
      Language.hi: 'सेंटीम',
    },
    subUnitInMainUnit: 100,
  );

  /// Japanese Yen (JPY) — no fractional subunit in common usage
  static const japaneseYen = CurrencyConfig(
    code: 'JPY',
    mainUnits: {
      Language.fa: 'ین',
      Language.en: 'yen',
      Language.tr: 'yen',
      Language.ar: 'ين',
      Language.es: 'yen',
      Language.hi: 'येन',
    },
  );

  /// Chinese Yuan Renminbi (CNY)
  static const chineseYuan = CurrencyConfig(
    code: 'CNY',
    mainUnits: {
      Language.fa: 'یوان',
      Language.en: 'yuan',
      Language.tr: 'yuan',
      Language.ar: 'يوان',
      Language.es: 'yuan',
      Language.hi: 'युआन',
    },
    subUnits: {
      Language.fa: 'فن',
      Language.en: 'fen',
      Language.tr: 'fen',
      Language.ar: 'فن',
      Language.es: 'fen',
      Language.hi: 'फ़ेन',
    },
    subUnitInMainUnit: 100,
  );

  /// Indian Rupee (INR)
  static const indianRupee = CurrencyConfig(
    code: 'INR',
    mainUnits: {
      Language.fa: 'روپیه هند',
      Language.en: 'indian rupee',
      Language.tr: 'hint rupisi',
      Language.ar: 'روبية هندية',
      Language.es: 'rupia india',
      Language.hi: 'रुपया',
    },
    subUnits: {
      Language.fa: 'پایسه',
      Language.en: 'paise',
      Language.tr: 'paise',
      Language.ar: 'بيسة',
      Language.es: 'paisa',
      Language.hi: 'पैसा',
    },
    subUnitInMainUnit: 100,
  );

  /// South Korean Won (KRW) — no fractional subunit in common usage
  static const southKoreanWon = CurrencyConfig(
    code: 'KRW',
    mainUnits: {
      Language.fa: 'وون',
      Language.en: 'won',
      Language.tr: 'won',
      Language.ar: 'وون',
      Language.es: 'won',
      Language.hi: 'वॉन',
    },
  );

  /// Pakistani Rupee (PKR)
  static const pakistaniRupee = CurrencyConfig(
    code: 'PKR',
    mainUnits: {
      Language.fa: 'روپیه پاکستان',
      Language.en: 'pakistani rupee',
      Language.tr: 'pakistan rupisi',
      Language.ar: 'روبية باكستانية',
      Language.es: 'rupia pakistaní',
      Language.hi: 'पाकिस्तानी रुपया',
    },
    subUnits: {
      Language.fa: 'پایسه',
      Language.en: 'paisa',
      Language.tr: 'paisa',
      Language.ar: 'بيسة',
      Language.es: 'paisa',
      Language.hi: 'पैसा',
    },
    subUnitInMainUnit: 100,
  );

  /// Bangladeshi Taka (BDT)
  static const bangladeshiTaka = CurrencyConfig(
    code: 'BDT',
    mainUnits: {
      Language.fa: 'تاکا',
      Language.en: 'taka',
      Language.tr: 'taka',
      Language.ar: 'تاكا',
      Language.es: 'taka',
      Language.hi: 'टका',
    },
    subUnits: {
      Language.fa: 'پویشا',
      Language.en: 'poisha',
      Language.tr: 'poisha',
      Language.ar: 'بويشا',
      Language.es: 'poisha',
      Language.hi: 'पॉइशा',
    },
    subUnitInMainUnit: 100,
  );

  // Backward compatibility (deprecated)
  @Deprecated('Use iranianToman instead')
  static const tomanRial = iranianToman;

  @Deprecated('Use usDollar instead')
  static const dollarCent = usDollar;

  @Deprecated('Use euro instead')
  static const euroCent = euro;

  /// Get all available currency configurations
  static List<CurrencyConfig> getAllCurrencies() {
    return [
      iranianRial,
      iranianToman,
      usDollar,
      euro,
      canadianDollar,
      turkishLira,
      afghanAfghani,
      saudiRiyal,
      uaeDirham,
      qatariRiyal,
      kuwaitiDinar,
      iraqiDinar,
      libyanDinar,
      egyptianPound,
      britishPound,
      australianDollar,
      newZealandDollar,
      swissFranc,
      japaneseYen,
      chineseYuan,
      indianRupee,
      southKoreanWon,
      pakistaniRupee,
      bangladeshiTaka,
    ];
  }

  /// Look up a predefined currency by ISO-style [code] (case-insensitive).
  static CurrencyConfig? getByCode(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    for (final currency in getAllCurrencies()) {
      if (currency.code?.toUpperCase() == normalized) return currency;
    }
    return null;
  }

  /// Get currency by app's Currency enum
  static CurrencyConfig getByAppCurrency(dynamic appCurrency) {
    final currencyName = appCurrency.toString().split('.').last;

    switch (currencyName) {
      case 'rial':
        return iranianRial;
      case 'toman':
        return iranianToman;
      case 'dollar':
        return usDollar;
      case 'euro':
        return euro;
      case 'cad':
        return canadianDollar;
      case 'lira':
        return turkishLira;
      case 'afghani':
        return afghanAfghani;
      case 'sar':
      case 'saudiRiyal':
        return saudiRiyal;
      case 'aed':
      case 'uaeDirham':
        return uaeDirham;
      case 'qar':
      case 'qatariRiyal':
        return qatariRiyal;
      case 'kwd':
      case 'kuwaitiDinar':
        return kuwaitiDinar;
      case 'iqd':
      case 'iraqiDinar':
        return iraqiDinar;
      case 'lyd':
      case 'libyanDinar':
        return libyanDinar;
      case 'egp':
      case 'egyptianPound':
        return egyptianPound;
      case 'gbp':
      case 'britishPound':
        return britishPound;
      case 'aud':
      case 'australianDollar':
        return australianDollar;
      case 'nzd':
      case 'newZealandDollar':
        return newZealandDollar;
      case 'chf':
      case 'swissFranc':
        return swissFranc;
      case 'jpy':
      case 'japaneseYen':
        return japaneseYen;
      case 'cny':
      case 'chineseYuan':
        return chineseYuan;
      case 'inr':
      case 'indianRupee':
        return indianRupee;
      case 'krw':
      case 'southKoreanWon':
        return southKoreanWon;
      case 'pkr':
      case 'pakistaniRupee':
        return pakistaniRupee;
      case 'bdt':
      case 'bangladeshiTaka':
        return bangladeshiTaka;
      default:
        return iranianToman;
    }
  }

  /// Get currency by country/region name
  static CurrencyConfig? getByCountry(String countryName) {
    final country = countryName.toLowerCase().trim();

    if (country.contains('ایران') || country.contains('iran')) {
      return iranianToman;
    }
    if (country.contains('آمریکا') ||
        country.contains('america') ||
        country.contains('usa')) {
      return usDollar;
    }
    if (country.contains('اروپا') || country.contains('europe')) {
      return euro;
    }
    if (country.contains('کانادا') || country.contains('canada')) {
      return canadianDollar;
    }
    if (country.contains('ترکیه') || country.contains('turkey')) {
      return turkishLira;
    }
    if (country.contains('افغانستان') || country.contains('afghanistan')) {
      return afghanAfghani;
    }
    if (country.contains('سعود') || country.contains('saudi')) {
      return saudiRiyal;
    }
    if (country.contains('امارات') ||
        country.contains('emirates') ||
        country.contains('uae')) {
      return uaeDirham;
    }
    if (country.contains('قطر') || country.contains('qatar')) {
      return qatariRiyal;
    }
    if (country.contains('کویت') || country.contains('kuwait')) {
      return kuwaitiDinar;
    }
    if (country.contains('عراق') || country.contains('iraq')) {
      return iraqiDinar;
    }
    if (country.contains('لیبی') ||
        country.contains('ليبيا') ||
        country.contains('libya')) {
      return libyanDinar;
    }
    if (country.contains('مصر') || country.contains('egypt')) {
      return egyptianPound;
    }
    if (country.contains('بریتانیا') ||
        country.contains('انگلستان') ||
        country.contains('britain') ||
        country.contains('uk') ||
        country.contains('england')) {
      return britishPound;
    }
    if (country.contains('استرالیا') || country.contains('australia')) {
      return australianDollar;
    }
    if (country.contains('نیوزیلند') || country.contains('zealand')) {
      return newZealandDollar;
    }
    if (country.contains('سوئیس') || country.contains('switzerland')) {
      return swissFranc;
    }
    if (country.contains('ژاپن') ||
        country.contains('جاپان') ||
        country.contains('japan')) {
      return japaneseYen;
    }
    if (country.contains('چین') || country.contains('china')) {
      return chineseYuan;
    }
    if (country.contains('هند') || country.contains('india')) {
      return indianRupee;
    }
    if (country.contains('کره') || country.contains('korea')) {
      return southKoreanWon;
    }
    if (country.contains('پاکستان') || country.contains('pakistan')) {
      return pakistaniRupee;
    }
    if (country.contains('بنگلادش') || country.contains('bangladesh')) {
      return bangladeshiTaka;
    }

    return null;
  }

  /// Check if this currency supports decimal/fractional amounts
  bool get hasSubUnit => subUnits != null;

  /// Add support for a new language easily
  CurrencyConfig addLanguage(
    Language language,
    String mainUnit, [
    String? subUnit,
  ]) {
    final newMainUnits = Map<Language, String>.from(mainUnits);
    newMainUnits[language] = mainUnit;

    Map<Language, String>? newSubUnits;
    if (subUnits != null || subUnit != null) {
      newSubUnits = Map<Language, String>.from(subUnits ?? {});
      if (subUnit != null) {
        newSubUnits[language] = subUnit;
      }
    }

    // A new Arabic label replaces the Arabic forms it would otherwise hide.
    final replacesArabic = language == Language.ar;
    return CurrencyConfig(
      mainUnits: newMainUnits,
      subUnits: newSubUnits,
      subUnitInMainUnit: subUnitInMainUnit,
      code: code,
      arabicMainForms: replacesArabic ? null : arabicMainForms,
      arabicSubForms: replacesArabic && subUnit != null ? null : arabicSubForms,
    );
  }

  @override
  String toString() {
    final codePart = code != null ? 'code: $code, ' : '';
    final mainUnitsStr = mainUnits.entries
        .map((e) => '${e.key.code}:${e.value}')
        .join(', ');
    if (hasSubUnit) {
      final subUnitsStr = subUnits!.entries
          .map((e) => '${e.key.code}:${e.value}')
          .join(', ');
      return 'CurrencyConfig(${codePart}mainUnits: {$mainUnitsStr}, subUnits: {$subUnitsStr}, ratio: $subUnitInMainUnit)';
    } else {
      return 'CurrencyConfig(${codePart}mainUnits: {$mainUnitsStr}, no decimals)';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CurrencyConfig &&
        other.code == code &&
        _mapEquals(other.mainUnits, mainUnits) &&
        _mapEquals(other.subUnits, subUnits) &&
        other.subUnitInMainUnit == subUnitInMainUnit &&
        other.arabicMainForms == arabicMainForms &&
        other.arabicSubForms == arabicSubForms;
  }

  @override
  int get hashCode {
    return code.hashCode ^
        mainUnits.hashCode ^
        subUnits.hashCode ^
        subUnitInMainUnit.hashCode ^
        arabicMainForms.hashCode ^
        arabicSubForms.hashCode;
  }

  bool _mapEquals<K, V>(Map<K, V>? a, Map<K, V>? b) {
    if (a == null) return b == null;
    if (b == null || a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || b[key] != a[key]) return false;
    }
    return true;
  }
}
