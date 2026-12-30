import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Name and email of the signed-in account, as shown on screen.
class UserIdentity {
  final String name;
  final String email;

  const UserIdentity({required this.name, required this.email});

  /// The name falls back to the first part of the email, then to "Trekker".
  factory UserIdentity.current([AuthService? authService]) {
    var name = '';
    var email = '';
    try {
      final User? user = (authService ?? AuthService.instance).currentUser;
      name = user?.displayName?.trim() ?? '';
      email = user?.email?.trim() ?? '';
    } catch (e) {
      debugPrint('Could not read the signed-in user: $e');
    }
    if (name.isEmpty) name = email.split('@').first;
    return UserIdentity(name: name.isEmpty ? 'Trekker' : name, email: email);
  }

  String get firstName => name.split(RegExp(r'\s+')).first;
}
