import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../firebase_options.dart';
import '../../widgets/brand_logo.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'auth_gate.dart';

/// Initializes Firebase before showing the app. Renders a branded loader while
/// initializing and a recoverable error screen if it fails or times out, so the
/// UI never freezes on the native splash.
class FirebaseInitGate extends StatefulWidget {
  const FirebaseInitGate({super.key});

  @override
  State<FirebaseInitGate> createState() => _FirebaseInitGateState();
}

class _FirebaseInitGateState extends State<FirebaseInitGate> {
  late Future<FirebaseApp> _init;

  @override
  void initState() {
    super.initState();
    _init = _initialize();
  }

  Future<FirebaseApp> _initialize() async {
    try {
      return await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ).timeout(const Duration(seconds: 15));
    } on FirebaseException catch (e) {
      // The native google-services plugin may have already created the default
      // app — reuse it instead of failing.
      if (e.code == 'duplicate-app') return Firebase.app();
      rethrow;
    }
  }

  void _retry() => setState(() => _init = _initialize());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseApp>(
      future: _init,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            return _InitError(error: snapshot.error!, onRetry: _retry);
          }
          return const AuthGate();
        }
        return const _InitLoading();
      },
    );
  }
}

class _InitLoading extends StatelessWidget {
  const _InitLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: Center(child: BrandLogo(size: 220)),
    );
  }
}

class _InitError extends StatelessWidget {
  const _InitError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                color: AppColors.primary,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                "Couldn't connect to the server",
                textAlign: TextAlign.center,
                style: AppTextStyles.h2(),
              ),
              const SizedBox(height: 8),
              Text(
                'Please check your connection and try again.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: onRetry,
                child: Text(
                  'Retry',
                  style: AppTextStyles.h3(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
