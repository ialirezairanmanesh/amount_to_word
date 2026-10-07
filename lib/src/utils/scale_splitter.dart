import 'package:amount_to_word/src/number_format.dart';

/// Splits integers into scale groups for word conversion.
class ScaleSplitter {
  ScaleSplitter._();

  /// Groups from least-significant to most-significant.
  ///
  /// International: groups of 3 (… billion, million, thousand, units).
  /// Indian: first group of 3, then groups of 2 (… crore, lakh, thousand, units).
  static List<int> groups(BigInt value, NumberingSystem system) {
    if (value < BigInt.zero) {
      throw ArgumentError('Negative numbers are not supported');
    }
    if (value == BigInt.zero) return [0];

    final result = <int>[];
    var temp = value;

    if (system == NumberingSystem.indian) {
      result.add((temp % BigInt.from(1000)).toInt());
      temp ~/= BigInt.from(1000);
      while (temp > BigInt.zero) {
        result.add((temp % BigInt.from(100)).toInt());
        temp ~/= BigInt.from(100);
      }
    } else {
      while (temp > BigInt.zero) {
        result.add((temp % BigInt.from(1000)).toInt());
        temp ~/= BigInt.from(1000);
      }
    }

    return result;
  }

  /// Same as [groups] for Dart [int] values.
  static List<int> groupsInt(int value, NumberingSystem system) {
    return groups(BigInt.from(value), system);
  }
}
