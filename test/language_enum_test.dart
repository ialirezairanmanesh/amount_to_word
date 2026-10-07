import 'package:flutter_test/flutter_test.dart';
import 'package:amount_to_word/amount_to_word.dart';

void main() {
  group('Language Enum Tests', () {
    test('all supported languages', () {
      expect(Language.values.length, 6);
      expect(Language.values.contains(Language.fa), true);
      expect(Language.values.contains(Language.en), true);
      expect(Language.values.contains(Language.tr), true);
      expect(Language.values.contains(Language.ar), true);
      expect(Language.values.contains(Language.es), true);
      expect(Language.values.contains(Language.hi), true);
    });

    test('language properties', () {
      expect(Language.fa.code, 'fa');
      expect(Language.fa.name, 'Persian');

      expect(Language.en.code, 'en');
      expect(Language.en.name, 'English');

      expect(Language.tr.code, 'tr');
      expect(Language.tr.name, 'Turkish');

      expect(Language.ar.code, 'ar');
      expect(Language.ar.name, 'Arabic');

      expect(Language.es.code, 'es');
      expect(Language.es.name, 'Spanish');

      expect(Language.hi.code, 'hi');
      expect(Language.hi.name, 'Hindi');
    });

    test('fromCode method', () {
      expect(Language.fromCode('fa'), Language.fa);
      expect(Language.fromCode('en'), Language.en);
      expect(Language.fromCode('tr'), Language.tr);
      expect(Language.fromCode('ar'), Language.ar);
      expect(Language.fromCode('es'), Language.es);
      expect(Language.fromCode('hi'), Language.hi);

      expect(Language.fromCode('invalid'), null);
      expect(Language.fromCode(''), null);
      expect(Language.fromCode('FR'), null); // Case sensitive
    });

    test('fromCode case sensitivity', () {
      expect(Language.fromCode('FA'), null);
      expect(Language.fromCode('EN'), null);
      expect(Language.fromCode('TR'), null);
      expect(Language.fromCode('Fa'), null);
    });

    test('language codes are unique', () {
      final codes = Language.values.map((lang) => lang.code).toSet();
      expect(codes.length, Language.values.length);
    });

    test('language names are unique', () {
      final names = Language.values.map((lang) => lang.name).toSet();
      expect(names.length, Language.values.length);
    });

    test('toString representation', () {
      expect(Language.fa.toString(), 'Language.fa');
      expect(Language.en.toString(), 'Language.en');
      expect(Language.tr.toString(), 'Language.tr');
      expect(Language.ar.toString(), 'Language.ar');
      expect(Language.es.toString(), 'Language.es');
      expect(Language.hi.toString(), 'Language.hi');
    });
  });
}
