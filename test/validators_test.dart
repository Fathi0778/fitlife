import 'package:fitlife/core/validators/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('rejects an empty email', () {
      expect(Validators.email(''), isNotNull);
    });
    test('rejects an invalid email format', () {
      expect(Validators.email('fathima@'), isNotNull);
    });
    test('accepts a valid email', () {
      expect(Validators.email('fathima@example.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('rejects passwords shorter than 6 characters', () {
      expect(Validators.password('ab1'), isNotNull);
    });
    test('rejects passwords without a number', () {
      expect(Validators.password('abcdefg'), isNotNull);
    });
    test('accepts a valid password', () {
      expect(Validators.password('fitlife1'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('rejects mismatched passwords', () {
      expect(Validators.confirmPassword('fitlife2', 'fitlife1'), isNotNull);
    });
    test('accepts matching passwords', () {
      expect(Validators.confirmPassword('fitlife1', 'fitlife1'), isNull);
    });
  });

  group('Validators.name', () {
    test('rejects an empty name', () {
      expect(Validators.name('  '), isNotNull);
    });
    test('accepts a valid name', () {
      expect(Validators.name('Fathima'), isNull);
    });
  });
}