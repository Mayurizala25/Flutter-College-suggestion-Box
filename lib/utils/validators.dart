class Validators {
  static String? email(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter email';
    final re = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+");
    if (!re.hasMatch(s)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? v) {
    final s = (v ?? '');
    if (s.isEmpty) return 'Enter password';
    if (s.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? phone(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter phone number';
    if (s.length < 8) return 'Enter a valid phone number';
    return null;
  }
}
