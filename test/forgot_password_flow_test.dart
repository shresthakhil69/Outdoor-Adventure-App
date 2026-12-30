import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:outdoor_adventure/view/forgot_password_screen.dart';
import 'package:outdoor_adventure/view/home_screen.dart';
import 'package:outdoor_adventure/view/login_screen.dart';
import 'package:outdoor_adventure/services/auth_service.dart';
import 'package:outdoor_adventure/constants/sample_trails.dart';
import 'package:outdoor_adventure/model/marker_model.dart';
import 'package:outdoor_adventure/model/trail_model.dart';
import 'package:outdoor_adventure/repo/trail_repo.dart';
import 'package:outdoor_adventure/viewmodel/trail_view_model.dart';

class _FakeTrailRepo implements TrailRepo {
  @override
  Future<List<TrailModel>> getAllTrails() async => [];

  @override
  Future<List<TrailModel>> getTrails() async => sampleTrails;

  @override
  Future<TrailModel?> getTrailById(String id) async => null;

  @override
  Future<List<MarkerModel>> getPointsOfInterest(String trailId) async => [];

  @override
  Future<void> seedTrails(List<TrailModel> trails) async {}
}

class _FakeUser extends Fake implements User {
  @override
  final String? displayName;

  @override
  final String? email;

  @override
  String? get photoURL => null;

  _FakeUser({this.displayName, this.email});
}

class _FakeUserCredential extends Fake implements UserCredential {
  @override
  final User? user;

  _FakeUserCredential({required this.user});
}

class _StubAuthService extends AuthService {
  final List<String> resetEmails = [];
  Object? resetError;

  String activePassword = 'old-password';
  String? lastLoginEmail;
  String? lastLoginPassword;
  User? signedInUser;

  _StubAuthService() : super(isWeb: false);

  @override
  User? get currentUser => signedInUser;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (resetError != null) throw resetError!;
    resetEmails.add(email);
    // Simulate user completing the reset link with a new password.
    activePassword = 'new-password-2026';
  }

  @override
  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    lastLoginEmail = email;
    lastLoginPassword = password;
    if (password != activePassword) {
      throw const EmailSignInException('Wrong email or password');
    }
    final user = _FakeUser(displayName: 'Tenzing', email: email);
    signedInUser = user;
    return _FakeUserCredential(user: user);
  }
}

Widget _buildTestApp({required _StubAuthService authService}) {
  return ChangeNotifierProvider<TrailViewModel>(
    create: (_) => TrailViewModel(repo: _FakeTrailRepo()),
    child: MaterialApp(
    home: LoginScreen(authService: authService),
    routes: {
      '/login': (_) => LoginScreen(authService: authService),
      '/home': (_) => const HomeScreen(),
      '/forgot': (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        final initialEmail = args is String ? args : null;
        return ForgotPasswordScreen(
          authService: authService,
          initialEmail: initialEmail,
        );
      },
    },
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Forgot password & immediate login flow', () {
    testWidgets('Forgot password link is visible on LoginScreen and opens reset screen',
        (tester) async {
      final authService = _StubAuthService();
      await tester.pumpWidget(_buildTestApp(authService: authService));

      final forgotLink = find.text('Forgot password?');
      expect(forgotLink, findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'tenzing@example.com',
      );
      await tester.ensureVisible(forgotLink);
      await tester.tap(forgotLink);
      await tester.pumpAndSettle();

      expect(find.text('Forgot Password'), findsOneWidget);
      expect(find.text('tenzing@example.com'), findsOneWidget);
    });

    testWidgets('validates email before sending reset link', (tester) async {
      final authService = _StubAuthService();
      await tester.pumpWidget(_buildTestApp(authService: authService));

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send Reset Link'));
      await tester.pump();
      expect(find.text('Enter your email'), findsOneWidget);
      expect(authService.resetEmails, isEmpty);

      await tester.enterText(find.byType(TextFormField), 'not-an-email');
      await tester.tap(find.text('Send Reset Link'));
      await tester.pump();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(authService.resetEmails, isEmpty);
    });

    testWidgets(
        'sends reset link, shows simple confirmation wording, and logs in with new password immediately',
        (tester) async {
      final authService = _StubAuthService();
      await tester.pumpWidget(_buildTestApp(authService: authService));

      // Navigate from LoginScreen to ForgotPasswordScreen.
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      // Request reset link.
      await tester.enterText(find.byType(TextFormField), 'tenzing@example.com');
      await tester.tap(find.text('Send Reset Link'));
      await tester.pumpAndSettle();

      expect(authService.resetEmails, ['tenzing@example.com']);
      expect(find.text('Check your email'), findsOneWidget);
      expect(
        find.text(
          'We sent a password reset link to tenzing@example.com. '
          'Open the link in your email to set a new password, then come back to log in.',
        ),
        findsOneWidget,
      );

      // Return to LoginScreen with email prefilled.
      await tester.tap(find.text('Back to Log In'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In to Trail Pass'), findsOneWidget);
      expect(find.text('tenzing@example.com'), findsOneWidget);

      // Log in with the new password immediately.
      final passwordField = find.byType(TextFormField).at(1);
      await tester.enterText(passwordField, 'new-password-2026');
      final loginButton = find.text('Log In to Trail Pass');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(authService.lastLoginEmail, 'tenzing@example.com');
      expect(authService.lastLoginPassword, 'new-password-2026');
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('shows friendly error when password reset fails', (tester) async {
      final authService = _StubAuthService()
        ..resetError = const PasswordResetException(
          'No account was found with that email address.',
        );
      await tester.pumpWidget(_buildTestApp(authService: authService));

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'unknown@example.com');
      await tester.tap(find.text('Send Reset Link'));
      await tester.pumpAndSettle();

      expect(
        find.text('No account was found with that email address.'),
        findsOneWidget,
      );
      expect(find.text('Check your email'), findsNothing);
    });

    testWidgets('shows Wrong email or password and keeps email filled on bad password',
        (tester) async {
      final authService = _StubAuthService();
      await tester.pumpWidget(_buildTestApp(authService: authService));

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'tenzing@example.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'wrong-pass',
      );
      final loginButton = find.text('Log In to Trail Pass');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text('Wrong email or password'), findsOneWidget);
      expect(find.text('tenzing@example.com'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });
  });
}
