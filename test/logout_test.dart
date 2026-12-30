import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/services/app_language.dart';
import 'package:outdoor_adventure/services/auth_service.dart';
import 'package:outdoor_adventure/view/profile_screen.dart';
import 'package:outdoor_adventure/view/settings_screen.dart';

class _FakeAuth extends AuthService {
  _FakeAuth({this.fails = false}) : super(isWeb: false);
  final bool fails;
  int signOuts = 0;

  @override
  User? get currentUser => null;

  @override
  Future<void> signOut() async {
    signOuts++;
    if (fails) throw Exception('offline');
  }
}

Future<void> _logOut(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(AppLanguage(
    notifier: ValueNotifier('English (US)'),
    child: MaterialApp(
      home: screen,
      routes: {'/login': (_) => const Text('login page')},
    ),
  ));
  final button = find.text('Log Out of Yak & Trail');
  await tester.scrollUntilVisible(button, 300,
      scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
  // The confirm button in the dialog.
  await tester.tap(find.widgetWithText(ElevatedButton, 'Log Out'));
  await tester.pumpAndSettle();
}

void main() {
  final screens = <String, Widget Function(AuthService)>{
    'profile': (auth) => ProfileScreen(authService: auth),
    'settings': (auth) => SettingsScreen(authService: auth),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} logout signs out', (tester) async {
      final auth = _FakeAuth();
      await _logOut(tester, entry.value(auth));
      expect(auth.signOuts, 1);
      expect(find.text('login page'), findsOneWidget);
    });

    testWidgets('${entry.key} stays put if sign out fails', (tester) async {
      final auth = _FakeAuth(fails: true);
      await _logOut(tester, entry.value(auth));
      expect(find.text('login page'), findsNothing);
      expect(find.textContaining('Could not log out'), findsOneWidget);
    });
  }
}
