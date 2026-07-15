import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../features/home/home_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';

/// Decides the entry screen from the Firebase auth state: signed-in users land
/// on the home screen, everyone else sees the splash / login flow.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authState,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.white,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        final user = snapshot.data;
        if (user != null) {
          // Make the user discoverable for invitations (login writes no profile).
          DatabaseService.instance.ensureProfile(user.uid, email: user.email);
          return const HomeScreen();
        }
        return const SplashScreen();
      },
    );
  }
}
