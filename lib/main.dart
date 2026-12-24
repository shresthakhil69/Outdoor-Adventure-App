import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'services/app_language.dart';
import 'constants/app_theme.dart';
import 'view/create_trip_screen.dart';
import 'constants/app_theme.dart';
import 'view/home_screen.dart';
import 'view/level_interest_screen.dart';
import 'view/login_screen.dart';
import 'view/my_trips_screen.dart';
import 'view/onboarding_screen.dart';
import 'view/profile_screen.dart';
import 'view/register_screen.dart';
import 'view/safety_hub_screen.dart';
import 'view/saved_screen.dart';
import 'view/settings_screen.dart';
import 'view/create_trip_screen.dart';
import 'viewmodel/favorite_view_model.dart';
import 'viewmodel/share_view_model.dart';
import 'viewmodel/trail_view_model.dart';
import 'viewmodel/trip_view_model.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase connected: ${Firebase.app().options.projectId}');
  } catch (e) {
    debugPrint('Firebase init warning: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TrailViewModel()),
        ChangeNotifierProvider(create: (_) => FavoriteViewModel()),
        ChangeNotifierProvider(create: (_) => TripViewModel()),
        ChangeNotifierProvider(create: (_) => ShareViewModel()),
      ],
      child: const MyApp(),
    ),
  );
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
          '/profile': (_) => const ProfileScreen(),
          '/edit-profile': (_) => const LevelInterestScreen(),
          '/level-interest': (_) => const LevelInterestScreen(),
          '/saved': (_) => const SavedScreen(),
          '/my-trips': (_) => const MyTripsScreen(),
          '/create-trip': (_) => const CreateTripScreen(),
          '/safety': (_) => const SafetyHubScreen(),
        },
      ),
    );
  }
}
