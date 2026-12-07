import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:outdoor_adventure/view/register_screen.dart';
import 'package:outdoor_adventure/services/auth_service.dart';

class _FakeUser extends Fake implements User {
  @override
  String? displayName;

  @override
  final String? email;

  _FakeUser({this.displayName, this.email});

  @override
  Future<void> updateDisplayName(String? displayName) async {
    this.displayName = displayName;
  }
}

class _FakeUserCredential extends Fake implements UserCredential {
  @override
  final User? user;

  _FakeUserCredential({required this.user});
}

class _StubRegisterAuthService extends AuthService {
  String? signedUpEmail;
  String? signedUpPassword;
  Object? signUpError;

  _FakeUser? _lastCreatedUser;

  _StubRegisterAuthService() : super(isWeb: false);

  String? get signedUpName => _lastCreatedUser?.displayName;

  @override
  Future<UserCredential?> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (signUpError != null) throw signUpError!;
    signedUpEmail = email.trim();
    signedUpPassword = password;
    _lastCreatedUser = _FakeUser(email: signedUpEmail);
    return _FakeUserCredential(user: _lastCreatedUser);
  }
}

Widget _buildTestApp(_StubRegisterAuthService authService) {
  return MaterialApp(
    home: RegisterScreen(authService: authService),
    routes: {
      '/level-interest': (_) => const Scaffold(
            body: Center(child: Text('Level & Interest Screen')),
          ),
    },
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('RegisterScreen email/password Firebase sign-up', () {
    testWidgets('validates fields and terms checkbox before calling signUp',
        (tester) async {
      final authService = _StubRegisterAuthService();
      await tester.pumpWidget(_buildTestApp(authService));

      final submitBtn = find.text('Create Trail Pass');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(
        find.text('You must agree to the trail safety protocols'),
        findsOneWidget,
      );
      expect(authService.signedUpEmail, isNull);
    });

    testWidgets(
        'calls AuthService.signUp and routes to /level-interest on success',
        (tester) async {
      final authService = _StubRegisterAuthService();
      await tester.pumpWidget(_buildTestApp(authService));

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Tenzing Norbu',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'tenzing@summit.np',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'summit2026',
      );

      final checkboxText = find.textContaining('Trail Safety Protocols');
      await tester.ensureVisible(checkboxText);
      await tester.tap(checkboxText);
      await tester.pump();

      final submitBtn = find.text('Create Trail Pass');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(authService.signedUpName, 'Tenzing Norbu');
      expect(authService.signedUpEmail, 'tenzing@summit.np');
      expect(authService.signedUpPassword, 'summit2026');
      expect(find.text('Level & Interest Screen'), findsOneWidget);
    });

    testWidgets('shows friendly Firebase error when email is already in use',
        (tester) async {
      final authService = _StubRegisterAuthService()
        ..signUpError = FirebaseAuthException(code: 'email-already-in-use');
      await tester.pumpWidget(_buildTestApp(authService));

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Tenzing Norbu',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'tenzing@summit.np',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'summit2026',
      );

      final checkboxText = find.textContaining('Trail Safety Protocols');
      await tester.ensureVisible(checkboxText);
      await tester.tap(checkboxText);
      await tester.pump();

      final submitBtn = find.text('Create Trail Pass');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('This email is already registered. Try logging in.'),
        findsOneWidget,
      );
      expect(find.text('Level & Interest Screen'), findsNothing);
    });
  });
}
