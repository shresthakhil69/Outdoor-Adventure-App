<<<<<<< HEAD
=======
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';
>>>>>>> 1d37e1fef1c9debcfffc979f5930976c36be5d53
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/level_interest_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'services/app_language.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint('Firebase connected: ${Firebase.app().options.projectId}');
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
<<<<<<< HEAD
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<String> _languageNotifier =
      ValueNotifier<String>('English (US)');

  @override
  void dispose() {
    _languageNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguage(
      notifier: _languageNotifier,
      child: MaterialApp(
        title: 'Yak & Trail',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const OnboardingScreen(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/home': (_) => const HomeScreen(),
          '/register': (_) => const RegisterScreen(),
          '/forgot': (_) => const Scaffold(
                body: Center(child: Text('Forgot password')),
              ),
          '/settings': (_) => const SettingsScreen(),
          '/edit-profile': (_) => const LevelInterestScreen(),
        },
      ),
=======
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yak & Trail',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const OnboardingScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/register': (_) =>  RegisterScreen(),

        '/forgot': (_) => const Scaffold(
          body: Center(child: Text('Forgot password')),
        ),
        '/settings': (_) => const SettingsScreen(),
        '/edit-profile': (_) => const LevelInterestScreen(),
        '/level-interest': (_) => const LevelInterestScreen(),
      },
>>>>>>> 1d37e1fef1c9debcfffc979f5930976c36be5d53
    );
  }
}