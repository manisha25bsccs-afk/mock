/// Shared form validation helpers for GroomGo auth and profile forms.
abstract final class FormValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[\w.+\-]+@[\w\-]+\.[\w.\-]{2,}$',
  );
  static final RegExp _hasLetter = RegExp(r'[A-Za-z]');
  static final RegExp _hasDigit = RegExp(r'\d');

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your full name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email address';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value) {
    final digitsOnly = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return 'Please enter your phone number';
    if (digitsOnly.length != 10) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please enter your password';
    if (raw.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? registerPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please create a password';
    if (raw.length < 8) return 'Password must be at least 8 characters';
    if (!_hasLetter.hasMatch(raw) || !_hasDigit.hasMatch(raw)) {
      return 'Include at least one letter and one number';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please confirm your password';
    if (raw != original) return 'Passwords do not match';
    return null;
  }
}
