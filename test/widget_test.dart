// Smoke test for the splash screen (no Firebase required).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:niyah/core/theme/app_theme.dart';
import 'package:niyah/features/splash/splash_screen.dart';

void main() {
  testWidgets('Splash renders Login and Register actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const SplashScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });
}
