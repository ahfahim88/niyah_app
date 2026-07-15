import 'package:flutter/material.dart';

/// Central color palette extracted from the Niyyah Figma design.
///
/// Keep every color the app uses here so screens never hardcode hex values.
class AppColors {
  AppColors._();

  /// Brand orange — primary actions, focused fields, the brand glow.
  static const Color primary = Color(0xFFFF9A4C);

  /// Near-black brand ink used for outlined buttons and dark surfaces.
  static const Color ink = Color(0xFF0C1405);

  /// Material 3 on-surface text color.
  static const Color onSurface = Color(0xFF1D1B20);

  /// Default screen background (Shade 1).
  static const Color background = Color(0xFFF6F6F6);

  /// White surfaces — cards, input fields, social buttons.
  static const Color surface = Colors.white;

  static const Color black = Color(0xFF000000);
  static const Color white = Colors.white;

  /// 50% black — placeholders and muted captions.
  static const Color muted = Color(0x80000000);

  /// Hairline dividers (the "or" rules, list separators).
  static const Color divider = Color(0x33000000);

  /// Success green used by the "You're all set" confirmation screens.
  static const Color success = Color(0xFF34A853);

  /// Soft orange wash behind the brand glow.
  static const Color glow = Color(0xFFFF9A4C);
}
