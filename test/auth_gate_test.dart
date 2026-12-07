import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:outdoor_adventure/services/auth_service.dart';
import 'package:outdoor_adventure/view/auth_gate.dart';
import 'package:outdoor_adventure/view/onboarding_screen.dart';

class _ThrowingAuth implements FirebaseAuth {
  final FirebaseAuthException error;
  _ThrowingAuth(this.error);
  @override
  Future<UserCredential> signInWithEmailAndPassword(
          {required String email, required String password}) async =>
      throw error;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('AuthGate shows Onboarding when signed out', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: AuthGate(authStateChanges: Stream<User?>.value(null)),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  test('email sign-in maps Firebase errors to EmailSignInException', () async {
    final service = AuthService(
      auth: _ThrowingAuth(FirebaseAuthException(code: 'wrong-password')),
    );
    expect(
      () => service.signInWithEmailAndPassword('a@b.com', 'x'),
      throwsA(isA<EmailSignInException>().having(
          (e) => e.message, 'message', 'Email or password is incorrect.')),
    );
  });
}
