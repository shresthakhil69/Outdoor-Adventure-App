import 'package:firebase_auth/firebase_auth.dart';

/// Id of the logged-in user. Falls back to 'guest' when nobody is signed in
/// or Firebase is not ready, so the screens still work while testing.
String currentUserId() {
  try {
    return FirebaseAuth.instance.currentUser?.uid ?? 'guest';
  } catch (_) {
    return 'guest';
  }
}
