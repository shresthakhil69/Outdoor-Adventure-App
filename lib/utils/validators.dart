/// Validates an email address input and returns a plain-English error message
/// if missing or malformed, or `null` when valid.
String? validateEmailAddress(String? value) {
  final trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) return 'Enter your email';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  return ok ? null : 'Enter a valid email address';
}
