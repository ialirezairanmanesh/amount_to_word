import 'number_formatter.dart';

/// Parsed numeric string with preserved decimal digits (no double rounding).
class ParsedNumericString {
  final bool isNegative;
  final String integerDigits;
  final String? decimalDigits;

  const ParsedNumericString({
    required this.isNegative,
    required this.integerDigits,
    this.decimalDigits,
  });

  /// Approximate [num] value (may lose precision for very large integers).
  num get asNum {
    final intPart = int.tryParse(integerDigits) ?? 0;
    if (decimalDigits == null || decimalDigits!.isEmpty) {
      return isNegative ? -intPart : intPart;
    }
    final value = double.parse('$integerDigits.$decimalDigits');
    return isNegative ? -value : value;
  }

  BigInt get asBigInt {
    final value = BigInt.parse(integerDigits);
    return isNegative ? -value : value;
  }
}

/// Richer parsing for numeric strings (Latin / Persian / Arabic-Indic digits).
class NumericStringParser {
  NumericStringParser._();

  /// Parse a numeric string into structured parts.
  ///
  /// Accepts:
  /// - Persian / Arabic-Indic digits
  /// - Optional leading `+` / `-`
  /// - Thousand separators: `,`, space, `_`
  /// - Decimal separators: `.` or `,` (European `1.234,56` when both present)
  ///
  /// Throws [FormatException] if the string is not a valid number.
  static ParsedNumericString parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      throw FormatException('Invalid numeric string: "$input"');
    }

    var latin = NumberFormatter.toLatinDigits(trimmed);

    var isNegative = false;
    if (latin.startsWith('-')) {
      isNegative = true;
      latin = latin.substring(1).trimLeft();
    } else if (latin.startsWith('+')) {
      latin = latin.substring(1).trimLeft();
    }

    // Remove spaces, underscores, and Arabic/Persian thousands separators
    latin = latin.replaceAll(RegExp(r'[\s_\u066C\u060C\u2019]'), '');

    if (latin.isEmpty || !RegExp(r'^[\d.,]+$').hasMatch(latin)) {
      throw FormatException('Invalid numeric string: "$input"');
    }

    final normalized = _normalizeSeparators(latin);
    final parts = normalized.split('.');
    if (parts.length > 2) {
      throw FormatException('Invalid numeric string: "$input"');
    }

    var integerDigits = parts[0];
    if (integerDigits.isEmpty) integerDigits = '0';
    if (!RegExp(r'^\d+$').hasMatch(integerDigits)) {
      throw FormatException('Invalid numeric string: "$input"');
    }

    String? decimalDigits;
    if (parts.length == 2) {
      decimalDigits = parts[1];
      if (decimalDigits.isEmpty || !RegExp(r'^\d+$').hasMatch(decimalDigits)) {
        throw FormatException('Invalid numeric string: "$input"');
      }
      if (decimalDigits.replaceAll('0', '').isEmpty) {
        decimalDigits = null;
      }
    }

    return ParsedNumericString(
      isNegative: isNegative,
      integerDigits: integerDigits.replaceFirst(RegExp(r'^0+(?=.)'), ''),
      decimalDigits: decimalDigits,
    );
  }

  /// Parse to [num] (convenience).
  static num parseNum(String input) => parse(input).asNum;

  /// Decide decimal vs thousand separators.
  static String _normalizeSeparators(String input) {
    final hasDot = input.contains('.');
    final hasComma = input.contains(',');

    if (hasDot && hasComma) {
      // Last separator is the decimal separator
      final lastDot = input.lastIndexOf('.');
      final lastComma = input.lastIndexOf(',');
      if (lastComma > lastDot) {
        // European: 1.234,56
        return input.replaceAll('.', '').replaceAll(',', '.');
      }
      // US: 1,234.56
      return input.replaceAll(',', '');
    }

    if (hasComma && !hasDot) {
      final lastComma = input.lastIndexOf(',');
      final after = input.substring(lastComma + 1);
      // If exactly 3 digits after a single comma group pattern → thousand sep
      // If 1–2 digits after last comma → decimal
      if (after.length <= 2) {
        return input.replaceAll(',', '.');
      }
      return input.replaceAll(',', '');
    }

    return input;
  }
}
