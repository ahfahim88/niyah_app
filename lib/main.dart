import 'package:flutter/material.dart';

import 'core/routing/app_router.dart';
import 'core/routing/firebase_init_gate.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Render immediately; Firebase is initialized inside [FirebaseInitGate] so a
  // slow or failing init degrades to a loader/error screen instead of freezing
  // on the native splash.
  runApp(const NiyyahApp());
}

class NiyyahApp extends StatelessWidget {
  const NiyyahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Niyyah',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const FirebaseInitGate(),
      onGenerateRoute: AppRouter.onGenerateRoute,
      // Tap anywhere outside a field to dismiss the keyboard.
      builder: (context, child) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        );
      },
    );
  }
}