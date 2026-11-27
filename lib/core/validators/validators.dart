/// Reusable form validation rules.
/// Each method returns an error message, or null when the value is valid.
class Validators {
  Validators._();

  static final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final RegExp _hasLetter = RegExp(r'[A-Za-z]');
  static final RegExp _hasNumber = RegExp(r'[0-9]');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your full name';
    if (text.length < 2) return 'Name must be at least 2 characters';
    if (text.length > 50) return 'Name must be 50 characters or fewer';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email address';
    if (!_emailPattern.hasMatch(text)) return 'Please enter a valid email address';
    return null;
  }

  /// Used when creating a password (registration).
  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter a password';
    if (text.length < 6) return 'Password must be at least 6 characters';
    if (!_hasLetter.hasMatch(text) || !_hasNumber.hasMatch(text)) {
      return 'Password must contain at least one letter and one number';
    }
    return null;
  }

  /// Used on the login screen: only checks that something was entered.
  static String? loginPassword(String? value) {
    if ((value ?? '').isEmpty) return 'Please enter your password';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  /// Whole numbers within a sensible range (rejects negatives and text).
  static String? wholeNumber(
    String? value, {
    required String field,
    required int min,
    required int max,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter $field';
    final number = int.tryParse(text);
    if (number == null) return 'Please enter a whole number';
    if (number < min || number > max) {
      return 'Enter a value between $min and $max';
    }
    return null;
  }

  /// Decimal numbers within a sensible range, e.g. 7.5 hours.
  static String? decimalNumber(
    String? value, {
    required String field,
    required double min,
    required double max,
  }) {
    final text = (value?.trim() ?? '').replaceAll(',', '.');
    if (text.isEmpty) return 'Please enter $field';
    final number = double.tryParse(text);
    if (number == null || number.isNaN) return 'Please enter a valid number';
    if (number < min || number > max) {
      return 'Enter a value between ${_short(min)} and ${_short(max)}';
    }
    return null;
  }

  static String _short(double value) {
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toString();
  }
}