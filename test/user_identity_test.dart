import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/services/app_language.dart';
import 'package:outdoor_adventure/services/auth_service.dart';
import 'package:outdoor_adventure/utils/user_identity.dart';
import 'package:outdoor_adventure/view/profile_screen.dart';
import 'package:outdoor_adventure/view/settings_screen.dart';

class _FakeUser extends Fake implements User {
  _FakeUser(this.displayName, this.email);

  @override
  final String? displayName;
  @override
  final String? email;
}

class _FakeAuth extends AuthService {
  _FakeAuth(this.name, this.mail) : super(isWeb: false);
  final String? name;
  final String? mail;

  @override
  User? get currentUser => _FakeUser(name, mail);
}

Widget _app(Widget screen) => AppLanguage(
      notifier: ValueNotifier('English (US)'),
      child: MaterialApp(home: screen),
    );

void main() {
  final auth = _FakeAuth('Asha Gurung', 'asha@example.com');

  testWidgets('profile shows the signed-in name and email', (tester) async {
    await tester.pumpWidget(_app(ProfileScreen(authService: auth)));
    expect(find.text('Asha Gurung'), findsOneWidget);
    expect(find.text('asha@example.com'), findsOneWidget);
    expect(find.textContaining('Pemba'), findsNothing);
  });

  testWidgets('settings shows the signed-in name and email', (tester) async {
    await tester.pumpWidget(_app(SettingsScreen(authService: auth)));
    expect(find.text('Asha Gurung'), findsOneWidget);
    expect(find.text('asha@example.com'), findsOneWidget);
    expect(find.textContaining('Pemba'), findsNothing);
  });

  test('uses the email when the account has no name', () {
    final user = UserIdentity.current(_FakeAuth(null, 'asha@example.com'));
    expect(user.name, 'asha');
  });
}
