import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/level_interest_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'services/app_language.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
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
    );
  }
}