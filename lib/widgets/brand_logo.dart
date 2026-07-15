import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/app_colors.dart';

/// The Niyyah brand mark: a soft orange radial glow with the white "N".
///
/// The Figma glow is a blurred orange circle; we reproduce it with a
/// [RadialGradient] so it stays crisp at any resolution.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 262, this.glowOpacity = 1.0});

  /// Diameter of the glow area. The "N" scales to ~41% of this.
  final double size;
  final double glowOpacity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft radial glow.
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.glow.withValues(alpha: 0.85 * glowOpacity),
                  AppColors.glow.withValues(alpha: 0.45 * glowOpacity),
                  AppColors.glow.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
          // The white N.
          SvgPicture.asset(
            'assets/images/logo_n.svg',
            width: size * 0.41,
            colorFilter: const ColorFilter.mode(
              AppColors.white,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}

/// The brand mark inside a rounded white badge — used in auth screen headers.
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.size = 80});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(size * 0.35),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 15,
          ),
        ],
      ),
      child: Center(child: BrandLogo(size: size * 0.95)),
    );
  }
}
