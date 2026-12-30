import '../model/invite_model.dart';

/// Checks what the organizer types in the "Invite friends" box (US35).
class InviteValidator {
  InviteValidator._();

  static final RegExp _username = RegExp(r'^[A-Za-z0-9_]{3,20}$');
  // Nepali mobile: 97/98 + 8 digits, with or without +977.
  static final RegExp _nepalMobile = RegExp(r'^(?:\+977)?9[78]\d{8}$');
  // Any other country: + then 8 to 15 digits.
  static final RegExp _international = RegExp(r'^\+[1-9]\d{7,14}$');
  static final RegExp _digitsOnly = RegExp(r'^\+?\d+$');

  static String _clean(String raw) =>
      raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');

  static InviteMethod methodOf(String raw) =>
      _digitsOnly.hasMatch(_clean(raw))
          ? InviteMethod.phone
          : InviteMethod.username;

  /// Returns null when the text is valid, otherwise a message to show.
  static String? validate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return 'Enter a username or phone number';

    if (methodOf(value) == InviteMethod.phone) {
      final c = _clean(value);
      if (_nepalMobile.hasMatch(c) || _international.hasMatch(c)) return null;
      return 'Enter a valid phone number, e.g. 98XXXXXXXX or +<country code>';
    }

    final name = value.startsWith('@') ? value.substring(1) : value;
    if (_username.hasMatch(name)) return null;
    return 'Username must be 3-20 letters, numbers or _';
  }

  /// Same person typed in different ways gives the same id.
  static String normalize(String raw) {
    final value = raw.trim();
    if (methodOf(value) == InviteMethod.phone) {
      final c = _clean(value);
      return c.startsWith('+') ? c : '+977$c';
    }
    return (value.startsWith('@') ? value.substring(1) : value).toLowerCase();
  }
}
