import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale from the Figma design — all "Outfit" (bundled variable font).
///
/// | Token | Weight    | Size | Line height |
/// |-------|-----------|------|-------------|
/// | H1    | Bold 700  | 28   | 36          |
/// | H2    | SemiBold  | 20   | 28          |
/// | H3    | Medium    | 16   | 24          |
/// | Body  | Regular   | 16   | 24          |
class AppTextStyles {
  AppTextStyles._();

  static const String family = 'Outfit';

  static TextStyle _outfit(
    double size,
    FontWeight weight,
    double lineHeight, {
    Color color = AppColors.black,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      letterSpacing: 0,
      color: color,
    );
  }

  /// 28 / Bold — page titles ("Login to Niyyah").
  static TextStyle h1({Color color = AppColors.black}) =>
      _outfit(28, FontWeight.w700, 36, color: color);

  /// 20 / SemiBold — button labels, section headers.
  static TextStyle h2({Color color = AppColors.black}) =>
      _outfit(20, FontWeight.w600, 28, color: color);

  /// 16 / Medium — field labels, social button labels.
  static TextStyle h3({Color color = AppColors.black}) =>
      _outfit(16, FontWeight.w500, 24, color: color);

  /// 16 / Regular — body copy, input text.
  static TextStyle body({Color color = AppColors.black}) =>
      _outfit(16, FontWeight.w400, 24, color: color);
}
