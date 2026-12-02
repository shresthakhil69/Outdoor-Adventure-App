import 'package:provider/provider.dart';
import 'viewmodel/trail_view_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'view/home_screen.dart';
import 'view/register_screen.dart';
import 'package:flutter/material.dart';
import 'view/level_interest_screen.dart';
import 'view/login_screen.dart';
import 'view/onboarding_screen.dart';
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
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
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
    );
  }
}