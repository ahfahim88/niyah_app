import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// A small horizontal cluster of overlapping circular avatars.
///
/// Photos aren't bundled, so each avatar is a colored disc with a person glyph
/// — swap in real images by passing [imageAssets] later.
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    this.count = 3,
    this.size = 32,
    this.overlap = 10,
  });

  final int count;
  final double size;
  final double overlap;

  static const _palette = [
    Color(0xFFE0524F),
    Color(0xFF2C2C2C),
    Color(0xFFB68B7A),
    Color(0xFF4C7DAF),
  ];

  @override
  Widget build(BuildContext context) {
    final width = size + (count - 1) * (size - overlap);
    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        children: List.generate(count, (i) {
          return Positioned(
            left: i * (size - overlap),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: _palette[i % _palette.length],
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2),
              ),
              child: Icon(Icons.person, size: size * 0.6, color: Colors.white70),
            ),
          );
        }),
      ),
    );
  }
}

/// A single circular avatar placeholder (orange person on a tinted disc).
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, this.size = 40, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color ?? AppColors.primary.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, size: size * 0.6, color: AppColors.primary),
    );
  }
}
