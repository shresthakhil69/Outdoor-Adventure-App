import 'package:provider/provider.dart';
import 'viewmodel/itinerary_view_model.dart';
import 'viewmodel/trail_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'view/auth_gate.dart';
import 'view/map_screen.dart';
import 'view/forgot_password_screen.dart';
import 'view/home_screen.dart';
import 'view/register_screen.dart';
import 'package:flutter/material.dart';
import 'view/level_interest_screen.dart';
import 'view/login_screen.dart';
import 'view/settings_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint('Firebase connected: ${Firebase.app().options.projectId}');
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TrailViewModel()),
        ChangeNotifierProvider(create: (_) => ItineraryViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  /// Overridable so tests can run without Firebase.
  final Stream<User?>? authStateChanges;
  const MyApp({super.key, this.authStateChanges});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yak & Trail',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AuthGate(authStateChanges: authStateChanges),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/register': (_) => const RegisterScreen(),

        '/forgot': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final initialEmail = args is String ? args : null;
          return ForgotPasswordScreen(initialEmail: initialEmail);
        },
        '/settings': (_) => const SettingsScreen(),
        '/level-interest': (_) => const LevelInterestScreen(),
        '/map': (_) => const MapScreen(),
      },
    );
  }
}