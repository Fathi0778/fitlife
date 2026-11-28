import 'package:fitlife/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters.duration', () {
    test('shows minutes under an hour', () {
      expect(Formatters.duration(45), '45 min');
    });
    test('shows whole hours', () {
      expect(Formatters.duration(120), '2 h');
    });
    test('shows hours and minutes', () {
      expect(Formatters.duration(135), '2 h 15 min');
    });
  });

  group('Formatters.initials', () {
    test('uses first and last name', () {
      expect(Formatters.initials('Fathima Samha'), 'FS');
    });
    test('handles a single name', () {
      expect(Formatters.initials('samha'), 'S');
    });
  });
}