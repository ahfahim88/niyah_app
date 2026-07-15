// Renders every screen to a golden PNG for a headless visual pass.
// Run: flutter test --update-goldens test/golden/screens_golden_test.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:niyah/core/theme/app_theme.dart';
import 'package:niyah/features/auth/create_account_email_screen.dart';
import 'package:niyah/features/auth/create_account_screen.dart';
import 'package:niyah/features/auth/create_password_screen.dart';
import 'package:niyah/features/auth/forgot_password_screen.dart';
import 'package:niyah/features/auth/login_email_screen.dart';
import 'package:niyah/features/auth/login_phone_screen.dart';
import 'package:niyah/features/auth/success_screen.dart';
import 'package:niyah/features/auth/verify_screen.dart';
import 'package:niyah/features/goals/add_goals_screen.dart';
import 'package:niyah/features/home/home_empty_screen.dart';
import 'package:niyah/features/splash/splash_screen.dart';

Future<void> _shoot(
  WidgetTester tester,
  String name,
  Widget screen, {
  double height = 917,
}) async {
  await tester.binding.setSurfaceSize(Size(412, height));
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: screen,
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('images/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    await (FontLoader('Outfit')
          ..addFont(
            File('assets/fonts/Outfit.ttf').readAsBytes().then(
              (b) => ByteData.view(b.buffer),
            ),
          ))
        .load();

    // Material icon glyphs (chevron, eye, nav icons…) so they don't render as
    // tofu boxes in the goldens. Bundled automatically in the real app.
    const iconsPath =
        '/Users/masumappinion/Downloads/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(iconsPath).existsSync()) {
      await (FontLoader('MaterialIcons')
            ..addFont(
              File(iconsPath).readAsBytes().then((b) => ByteData.view(b.buffer)),
            ))
          .load();
    }
  });

  testWidgets('splash', (t) => _shoot(t, 'splash', const SplashScreen()));
  testWidgets('login_phone',
      (t) => _shoot(t, 'login_phone', const LoginPhoneScreen()));
  testWidgets('login_email',
      (t) => _shoot(t, 'login_email', const LoginEmailScreen()));
  testWidgets('create_account',
      (t) => _shoot(t, 'create_account', const CreateAccountScreen()));
  testWidgets('create_account_email',
      (t) => _shoot(t, 'create_account_email', const CreateAccountEmailScreen()));
  testWidgets('create_password',
      (t) => _shoot(t, 'create_password', const CreatePasswordScreen()));
  testWidgets('forgot_email',
      (t) => _shoot(t, 'forgot_email', const ForgotPasswordScreen(byEmail: true)));
  testWidgets('forgot_phone',
      (t) => _shoot(t, 'forgot_phone', const ForgotPasswordScreen(byEmail: false)));
  testWidgets('verify_number',
      (t) => _shoot(t, 'verify_number', const VerifyScreen(byEmail: false)));
  testWidgets('verify_email',
      (t) => _shoot(t, 'verify_email', const VerifyScreen(byEmail: true)));
  testWidgets('success', (t) => _shoot(t, 'success', const SuccessScreen()));
  testWidgets('home_empty',
      (t) => _shoot(t, 'home_empty', const HomeEmptyScreen()));
  testWidgets('add_goals',
      (t) => _shoot(t, 'add_goals', const AddGoalsScreen()));
  // NOTE: home, profile, goal_details, notification, invite_people and
  // invite_details are now data-driven (Firebase Auth + Realtime Database) and
  // can't render without a live backend — they're verified on a device instead.
}
