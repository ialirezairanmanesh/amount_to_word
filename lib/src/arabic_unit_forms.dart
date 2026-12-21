/// Arabic forms of a masculine currency noun, so the noun agrees with the
/// number before it (تمييز العدد).
///
/// Example for the Libyan dinar:
/// - [singular] `دينار ليبي`: 1, and after 100, 1000, … (مائة دينار ليبي)
/// - [dual] `ديناران ليبيان`: exactly 2, written without a number word
/// - [plural] `دنانير ليبية`: 3–10 (ثلاثة دنانير ليبية)
/// - [accusative] `ديناراً ليبياً`: 11–99 (أحد عشر ديناراً ليبياً)
class ArabicUnitForms {
  /// Form used for 1, 0, and counts whose last two digits are 00, 01 or 02.
  final String singular;

  /// Form used for exactly 2, without a number word.
  final String dual;

  /// Form used when the last two digits are 3–10.
  final String plural;

  /// Form used when the last two digits are 11–99.
  final String accusative;

  const ArabicUnitForms({
    required this.singular,
    required this.dual,
    required this.plural,
    required this.accusative,
  });

  /// The noun form that agrees with [count].
  String forCount(int count) {
    if (count == 2) return dual;
    final lastTwo = count.abs() % 100;
    if (lastTwo >= 3 && lastTwo <= 10) return plural;
    if (lastTwo >= 11) return accusative;
    return singular;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ArabicUnitForms &&
        other.singular == singular &&
        other.dual == dual &&
        other.plural == plural &&
        other.accusative == accusative;
  }

  @override
  int get hashCode => Object.hash(singular, dual, plural, accusative);
}
