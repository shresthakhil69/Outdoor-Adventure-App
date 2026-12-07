import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:outdoor_adventure/main.dart';
import 'package:outdoor_adventure/view/forgot_password_screen.dart';
import 'package:outdoor_adventure/view/login_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'MyApp /forgot route opens ForgotPasswordScreen and LoginScreen banner asset loads',
      (tester) async {
    await tester.pumpWidget(MyApp(authStateChanges: Stream.value(null)));

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/login');
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    // Verify the login banner uses an existing asset (no missing login_banner.jpg).
    final bannerImage = tester.widget<Image>(find.byType(Image).first);
    final assetImage = bannerImage.image as AssetImage;
    expect(assetImage.assetName, 'assets/images/annapurna.jpg');

    await tester.enterText(
      find.byType(TextFormField).first,
      'trail@example.com',
    );
    final forgotLink = find.text('Forgot password?');
    await tester.ensureVisible(forgotLink);
    await tester.tap(forgotLink);
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Forgot Password'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
    expect(find.text('trail@example.com'), findsOneWidget);
  });
}
