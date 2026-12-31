class FormValidator {
  static bool isValidEmail(String email) {
    return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  }

  static bool isValidPassword(String password, {int minLength = 8}) {
    final trimmed = password.trim();
    return trimmed.length >= minLength &&
        RegExp(r'[A-Z]').hasMatch(trimmed) &&
        RegExp(r'[a-z]').hasMatch(trimmed) &&
        RegExp(r'\d').hasMatch(trimmed) &&
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;/`~]').hasMatch(trimmed);
  }

  static bool isValidName(String name, {int minLength = 4}) {
    return name.trim().length >= minLength;
  }

  static bool isValidPhone(String phone, {int minLength = 7}) {
    return RegExp(r'^\d+$').hasMatch(phone.trim()) &&
        phone.trim().length >= minLength;
  }

  static String normalizePhoneNumber(String phone) {
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    return digitsOnly.replaceFirst(RegExp(r'^0+'), '');
  }

  static bool isValidPhoneForCountry(String phone, String countryCode) {
    final normalized = normalizePhoneNumber(phone);

    return switch (countryCode) {
      '+90' => RegExp(r'^5\d{9}$').hasMatch(normalized),
      '+964' => RegExp(r'^7\d{9}$').hasMatch(normalized),
      '+963' => RegExp(r'^9\d{8}$').hasMatch(normalized),
      _ => false,
    };
  }
}
