/// The rule as a plain function: testable without any widget.
String? validateEmail(String? v) {
  if (v == null || v.trim().isEmpty) return 'Enter your email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
    return 'Not an email';
  }
  return null;
}

String? validatePassword(String? v) =>
    (v == null || v.length < 8) ? 'At least 8 characters' : null;
