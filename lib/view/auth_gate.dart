import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

/// Chooses the start screen: Home for a signed-in user, Onboarding otherwise.
class AuthGate extends StatelessWidget {
  final Stream<User?>? authStateChanges;
  const AuthGate({super.key, this.authStateChanges});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authStateChanges ?? AuthService.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data != null
            ? const HomeScreen()
            : const OnboardingScreen();
      },
    );
  }
}
