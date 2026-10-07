import 'package:flutter/widgets.dart';

import 'language_enum.dart';

/// Flutter locale detection for [AmountToWords].
///
/// **Evaluation (Phase 5):** All converters, currencies, extensions, ordinals,
/// BigInt, and Indian numbering are pure Dart. The only Flutter surface is
/// reading `Localizations.localeOf(context)` here. A future pure-Dart package
/// can drop this file and the Flutter SDK dependency without changing outputs.
Language detectLanguageFromContext(BuildContext context) {
  final locale = Localizations.localeOf(context);
  final language = Language.fromCode(locale.languageCode);
  if (language != null) return language;
  return Language.en;
}
